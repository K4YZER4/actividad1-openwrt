#!/bin/sh
# Corre adentro de la Raspberry
cd "$(dirname "$0")" || exit 1
W=/www-demo

# 1. Detener el servidor antes de tocar archivos
for p in $(ps w | grep '[w]ww-demo' | awk '{print $1}'); do kill $p 2>/dev/null; done

# 2. Limpieza total de lo antiguo en /www-demo y /tmp/demo
rm -rf $W
mkdir -p $W/cgi-bin $W/fonts
rm -rf /tmp/demo

# 3. Copiar archivos nuevos y video de fondo
cp index.html $W/index.html
[ -f fondo.mp4 ] && cp fondo.mp4 $W/fondo.mp4
[ -d fonts ] && cp fonts/* $W/fonts/ 2>/dev/null

cp api.sh $W/cgi-bin/api.sh
sed -i 's/\r$//' $W/cgi-bin/api.sh
chmod +x $W/cgi-bin/api.sh

sed 's/\r$//' demo-users > /root/demo-users
echo ok > $W/ping.txt

# 4. Recrear scripts de control web_on y web_off
cat > /root/web_off.sh <<'EOF'
#!/bin/sh
for p in $(ps w | grep '[w]ww-demo' | awk '{print $1}'); do kill $p 2>/dev/null; done
EOF

cat > /root/web_on.sh <<'EOF'
#!/bin/sh
/root/web_off.sh
uhttpd -h /www-demo -p 0.0.0.0:8080
EOF
chmod +x /root/web_on.sh /root/web_off.sh

# 5. Encender el servidor uhttpd
/root/web_on.sh
sleep 1

echo "=========================================="
echo "Servidor actual y limpio en marcha."
ip -4 -o addr show | awk '{print "  http://" $4 ":8080"}' | sed 's#/[0-9]*:8080#:8080#'
echo "Admin: admin / Admin123@"
echo "Estado: Todos sin limite."
echo "=========================================="
