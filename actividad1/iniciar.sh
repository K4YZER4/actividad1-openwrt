#!/bin/sh
# Uso en Git Bash dentro de "Actividad 1":
#   sh iniciar.sh
#   sh iniciar.sh 192.168.1.1
#   sh iniciar.sh stop
cd "$(dirname "$0")" || exit 1
ACCION=iniciar
if [ "$1" = "stop" ]; then ACCION=stop; shift; fi
IP=${1:-192.168.1.1}

if [ "$ACCION" = "stop" ]; then
  ssh root@$IP "/root/web_off.sh && echo Servidor APAGADO"
  exit
fi

FILES="index.html api.sh demo-users pi_setup.sh"
[ -f fondo.mp4 ] && FILES="$FILES fondo.mp4"
[ -d fonts ] && FILES="$FILES fonts"

echo "Limpiando y subiendo archivos actualizados a root@$IP ..."
tar cf - $FILES | ssh root@$IP 'rm -rf /tmp/up && mkdir -p /tmp/up && cd /tmp/up && tar xf - && sh pi_setup.sh'
