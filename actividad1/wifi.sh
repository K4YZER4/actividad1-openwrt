#!/bin/sh
IP=${2:-192.168.1.1}
case "$1" in
  off) ssh root@$IP "wifi down && echo Wi-Fi de la Pi APAGADO";;
  on)  ssh root@$IP "wifi up && echo Wi-Fi de la Pi ENCENDIDO";;
  *)   echo "Uso: sh wifi.sh off|on [IP]";;
esac
