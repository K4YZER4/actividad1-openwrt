#!/bin/sh
cd "$(dirname "$0")" || exit 1
ACCION=iniciar
if [ "$1" = "stop" ]; then ACCION=stop; shift; fi
IP=${1:-192.168.1.1}

if [ "$ACCION" = "stop" ]; then
  ssh root@$IP "/root/web_off.sh && echo Servidor APAGADO"
  exit
fi

FILES="index.html api.sh pi_setup.sh"
[ -d fonts ] && FILES="$FILES fonts"

echo "Subiendo servidor de horario a root@$IP ..."
tar cf - $FILES | ssh root@$IP 'rm -rf /tmp/up && mkdir -p /tmp/up && cd /tmp/up && tar xf - && sh pi_setup.sh'
