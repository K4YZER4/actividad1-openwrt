#!/bin/sh
D=/tmp/demo
mkdir -p $D
echo "Content-Type: application/json"
echo "Cache-Control: no-store"
echo ""
q(){ echo "$QUERY_STRING" | tr '&' '\n' | sed -n "s/^$1=//p" | head -n1 | tr -cd '0-9'; }
A=$(echo "$QUERY_STRING" | tr '&' '\n' | sed -n "s/^a=//p" | head -n1 | tr -cd 'a-z')
W=$(q w); B=$(q b)
now=$(date +%s)
case "$A" in
programar)
  [ -z "$B" ] || [ "$B" -le 0 ] && B=1
  [ -z "$W" ] && W=0
  start=$((now + W * 60))
  end=$((start + B * 60))
  echo "$start:$end" > $D/horario
  echo "{\"ok\":true,\"start\":$start,\"end\":$end}"
  ;;
cancelar)
  rm -f $D/horario
  echo '{"ok":true}'
  ;;
status)
  if [ -f $D/horario ]; then
    val=$(cat $D/horario)
    st=$(echo "$val" | cut -d: -f1)
    en=$(echo "$val" | cut -d: -f2)
    if [ "$now" -ge "$en" ]; then
      rm -f $D/horario
      echo "{\"ok\":true,\"state\":\"libre\"}"
    elif [ "$now" -ge "$st" ]; then
      echo "{\"ok\":true,\"state\":\"bloqueado\",\"left\":$((en - now))}"
    else
      echo "{\"ok\":true,\"state\":\"esperando\",\"left\":$((st - now))}"
    fi
  else
    echo "{\"ok\":true,\"state\":\"libre\"}"
  fi
  ;;
*)
  echo '{"ok":false}'
  ;;
esac
