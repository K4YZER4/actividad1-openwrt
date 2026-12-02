#!/bin/sh
# Uso: sh iniciar.sh [IP]   (Git Bash, WSL, Linux, macOS). Ejecutalo desde cualquier carpeta.
IP=${1:-192.168.56.2}
cd "$(dirname "$0")/../.." || exit 1
tar -cf demo.tar actividad2 || exit 1
scp -O demo.tar root@$IP:/tmp/demo.tar || exit 1
ssh root@$IP "rm -rf /tmp/up && mkdir -p /tmp/up && cd /tmp/up && tar xf /tmp/demo.tar && sh actividad2/openwrt/setup.sh"
rm -f demo.tar
