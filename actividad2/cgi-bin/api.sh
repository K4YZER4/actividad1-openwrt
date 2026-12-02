#!/bin/sh
# API CGI real: lee y escribe el firewall de OpenWrt con uci. Sin simulaciones.
D=/tmp/demo; JOB=$D/job; PIDF=$D/pid; PINF=${PINF:-/etc/demo-pin}
mkdir -p $D
now=$(date +%s)
q(){ echo "$QUERY_STRING" | tr '&' '\n' | sed -n "s/^$1=//p" | head -n1; }
num(){ case "$1" in ''|*[!0-9]*) echo 0;; *) echo "$1";; esac; }
hjson(){ printf 'Content-Type: application/json\r\nCache-Control: no-store\r\n\r\n'; }
htext(){ printf 'Content-Type: text/plain; charset=utf-8\r\nCache-Control: no-store\r\n\r\n'; }
okpin(){ P=$(q pin); [ -n "$P" ] && [ "$P" = "$(cat $PINF 2>/dev/null)" ]; }
sd(){ h=$(date +%H); m=$(date +%M); s=$(date +%S); h=${h#0}; m=${m#0}; s=${s#0}; echo $(( ${h:-0}*3600 + ${m:-0}*60 + ${s:-0} )); }
hms(){ printf '%02d:%02d:%02d' $(($1/3600%24)) $(($1/60%60)) $(($1%60)); }

# cmds ESPERA DURACION METODO(sleep|time) ACCION(REJECT|DROP)
cmds(){
  i=$1; d=$2; m=$3; t=$4
  [ "$t" = DROP ] || t=REJECT
  if [ "$m" = time ]; then
    a=$(( $(sd) + i )); b=$(( a + d ))
    if [ "$b" -ge 86400 ]; then echo "# ERROR: el horario cruza la medianoche. Usa el metodo sleep o acorta el tiempo."; return 1; fi
    cat <<EOF
uci set firewall.demo_corte=rule
uci set firewall.demo_corte.name='Corte-demo'
uci set firewall.demo_corte.src='lan'
uci set firewall.demo_corte.dest='wan'
uci set firewall.demo_corte.proto='all'
uci set firewall.demo_corte.start_time='$(hms $a)'
uci set firewall.demo_corte.stop_time='$(hms $b)'
uci set firewall.demo_corte.utc_time='0'
uci set firewall.demo_corte.target='$t'
uci commit firewall
/etc/init.d/firewall reload
sleep $i
conntrack -F
sleep $d
uci delete firewall.demo_corte
uci commit firewall
/etc/init.d/firewall reload
rm -f $JOB $PIDF
EOF
  else
    cat <<EOF
sleep $i
uci set firewall.demo_corte=rule
uci set firewall.demo_corte.name='Corte-demo'
uci set firewall.demo_corte.src='lan'
uci set firewall.demo_corte.dest='wan'
uci set firewall.demo_corte.proto='all'
uci set firewall.demo_corte.target='$t'
uci commit firewall
/etc/init.d/firewall reload
conntrack -F
sleep $d
uci delete firewall.demo_corte
uci commit firewall
/etc/init.d/firewall reload
rm -f $JOB $PIDF
EOF
  fi
  return 0
}

limpiar(){
  [ -f $PIDF ] && kill $(cat $PIDF) 2>/dev/null
  if [ -n "$(uci -q get firewall.demo_corte)" ]; then
    uci delete firewall.demo_corte; uci commit firewall; /etc/init.d/firewall reload >/dev/null 2>&1
  fi
  rm -f $JOB $PIDF
}

A=$(q a); M=$(q m); T=$(q t)
case "$A" in
status)
  hjson
  est=libre; ini=0; fin=0
  if [ -f $JOB ]; then
    read ini fin < $JOB
    if [ "$now" -ge $((fin+15)) ]; then rm -f $JOB; ini=0; fin=0
    elif [ "$now" -ge "$ini" ] && [ "$now" -lt "$fin" ]; then est=cortando
    elif [ "$now" -lt "$ini" ]; then est=esperando; fi
  fi
  regla=false; [ -n "$(uci -q get firewall.demo_corte)" ] && regla=true
  printf '{"now":%s,"hora":"%s","estado":"%s","inicio":%s,"fin":%s,"regla":%s}' "$now" "$(date +%H:%M:%S)" "$est" "${ini:-0}" "${fin:-0}" "$regla"
  ;;
preview)
  htext; cmds $(num "$(q in)") $(num "$(q dur)") "$M" "$T"
  ;;
reglas)
  htext
  echo "# $(date +%H:%M:%S)  uci show firewall | grep demo_corte"
  uci show firewall 2>/dev/null | grep demo_corte || echo "(ninguna: no hay regla de corte)"
  echo "# nft: cadena forward_lan"
  nft list chain inet fw4 forward_lan 2>/dev/null | grep -i corte || echo "(ninguna)"
  ;;
plan)
  hjson
  if ! okpin; then printf '{"ok":false,"msg":"PIN incorrecto"}'; exit 0; fi
  i=$(num "$(q in)"); d=$(num "$(q dur)")
  if [ "$d" -lt 1 ] || [ "$d" -gt 86400 ] || [ "$i" -gt 604800 ]; then printf '{"ok":false,"msg":"Valores fuera de rango (duracion 1-86400 s)"}'; exit 0; fi
  limpiar
  if ! cmds $i $d "$M" "$T" > $D/job.sh; then printf '{"ok":false,"msg":"El horario cruza la medianoche: usa el metodo sleep"}'; exit 0; fi
  echo "$((now+i)) $((now+i+d))" > $JOB
  sh $D/job.sh > $D/job.log 2>&1 < /dev/null &
  echo $! > $PIDF
  printf '{"ok":true,"msg":"Programado","inicio":%s,"fin":%s}' "$((now+i))" "$((now+i+d))"
  ;;
cancel)
  hjson
  if ! okpin; then printf '{"ok":false,"msg":"PIN incorrecto"}'; exit 0; fi
  limpiar
  printf '{"ok":true,"msg":"Cancelado y regla borrada"}'
  ;;
*)
  hjson; printf '{"ok":false,"msg":"accion desconocida"}'
  ;;
esac
