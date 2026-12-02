# Instalar la parte REAL en OpenWrt

Desde la raiz del repositorio (donde estan index.html y actividad2/):

  Windows:   actividad2\openwrt\iniciar.bat
  Git Bash:  sh actividad2/openwrt/iniciar.sh

(Opcional: iniciar.bat 192.168.56.2 si tu OpenWrt tiene otra IP. Pide la contrasena de root.)

Luego:
  Participantes:  http://192.168.56.2:8080/
  Administrador:  http://192.168.56.2:8080/admin.html   PIN: Admin123

Cambiar PIN:  ssh root@192.168.56.2 "echo NuevoPin > /etc/demo-pin"
Errores:      ssh root@192.168.56.2 "cat /tmp/demo/job.log"
