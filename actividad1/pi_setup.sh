#!/bin/sh
cd "$(dirname "$0")" || exit 1
W=/www-demo

for p in $(ps w | grep '[w]ww-demo' | awk '{print $1}'); do kill $p 2>/dev/null; done

rm -rf $W
mkdir -p $W/cgi-bin $W/fonts
rm -rf /tmp/demo

cp index.html $W/index.html
[ -d fonts ] && cp fonts/* $W/fonts/ 2>/dev/null

cp api.sh $W/cgi-bin/api.sh
sed -i 's/\r$//' $W/cgi-bin/api.sh
chmod +x $W/cgi-bin/api.sh

echo ok > $W/ping.txt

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

/root/web_on.sh
sleep 1
echo "=========================================="
echo "Servidor de horario escolar en marcha."
ip -4 -o addr show | awk '{print "  http://" $4 ":8080"}' | sed 's#/[0-9]*:8080#:8080#'
echo "=========================================="
