#!/bin/sh
# Corre en OpenWrt (lo lanza iniciar.bat / iniciar.sh)
W=/www-demo
SRC=$(cd "$(dirname "$0")/.." && pwd)
echo "[1/6] Copiando la web a $W"
rm -rf $W; mkdir -p $W /tmp/demo
cp -r $SRC/. $W/
rm -rf $W/openwrt
chmod +x $W/cgi-bin/api.sh
echo "[2/6] PIN de administrador"
[ -f /etc/demo-pin ] || echo Admin123 > /etc/demo-pin
echo "      PIN actual: $(cat /etc/demo-pin)  (cambialo: echo NuevoPin > /etc/demo-pin)"
echo "[3/6] Hora local (MST) y limpieza de reglas viejas"
uci set system.@system[0].timezone=MST7
uci set system.@system[0].zonename=America/Hermosillo
uci commit system; /etc/init.d/system reload
uci -q delete firewall.demo_corte; uci commit firewall
echo "[4/6] Conexiones: que las ya abiertas no se cuelen tras el corte"
sysctl -w net.netfilter.nf_conntrack_tcp_loose=0 >/dev/null 2>&1
echo "net.netfilter.nf_conntrack_tcp_loose=0" > /etc/sysctl.d/99-demo.conf 2>/dev/null
if ! command -v conntrack >/dev/null; then
  echo "      instalando conntrack (necesita internet en la VM)"
  if command -v apk >/dev/null; then apk update >/dev/null 2>&1; apk add conntrack >/dev/null 2>&1
  else opkg update >/dev/null 2>&1; opkg install conntrack >/dev/null 2>&1; fi
fi
command -v conntrack >/dev/null && echo "      conntrack OK" || echo "      AVISO: sin conntrack; el corte solo afecta conexiones nuevas"
echo "[5/6] Scripts web_on.sh / web_off.sh"
cat > /root/web_on.sh <<'EOF'
#!/bin/sh
for p in $(ps w | grep '[w]ww-demo' | awk '{print $1}'); do kill $p; done
uhttpd -h /www-demo -p 0.0.0.0:8080
EOF
cat > /root/web_off.sh <<'EOF'
#!/bin/sh
for p in $(ps w | grep '[w]ww-demo' | awk '{print $1}'); do kill $p; done
EOF
chmod +x /root/web_on.sh /root/web_off.sh
grep -q web_on.sh /etc/rc.local || sed -i '/^exit 0/i /root/web_on.sh' /etc/rc.local
echo "[6/6] Arrancando la web en :8080"
/root/web_on.sh
sleep 1
netstat -ln | grep 8080
IP=$(uci -q get network.lan.ipaddr)
echo ""
echo "LISTO. Participantes:  http://$IP:8080/"
echo "       Administrador:  http://$IP:8080/admin.html"
