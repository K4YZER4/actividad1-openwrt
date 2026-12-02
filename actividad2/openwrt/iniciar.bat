@echo off
rem Uso: iniciar.bat [IP_de_OpenWrt]   (por defecto 192.168.56.2)
set IP=%1
if "%IP%"=="" set IP=192.168.56.2
cd /d "%~dp0..\.."
echo Empaquetando actividad2...
tar --format ustar -cf demo.tar actividad2 || goto :err
echo Subiendo a root@%IP% (pide la contrasena de root)...
scp -O demo.tar root@%IP%:/tmp/demo.tar || goto :err
echo Instalando...
ssh root@%IP% "rm -rf /tmp/up && mkdir -p /tmp/up && cd /tmp/up && tar xf /tmp/demo.tar && sh actividad2/openwrt/setup.sh"
del demo.tar
goto :eof
:err
echo Algo fallo. Revisa que ssh root@%IP% funcione.
