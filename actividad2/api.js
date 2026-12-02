/* Capa de datos. Modo REAL: habla con cgi-bin/api.sh en OpenWrt. Modo SIMULACION (GitHub Pages): imita lo mismo en el navegador. */
(function(){
const SIM_PIN='Admin123',K='openwrt_demo_sim',pad=n=>String(n).padStart(2,'0');
const hms=t=>pad(Math.floor(t/3600)%24)+':'+pad(Math.floor(t/60)%60)+':'+pad(t%60);
const nowS=()=>Math.floor(Date.now()/1000);
const sd=()=>{const d=new Date();return d.getHours()*3600+d.getMinutes()*60+d.getSeconds()};
function cmds(i,d,m,t){
 t=t==='DROP'?'DROP':'REJECT';
 const base=["uci set firewall.demo_corte=rule","uci set firewall.demo_corte.name='Corte-demo'","uci set firewall.demo_corte.src='lan'","uci set firewall.demo_corte.dest='wan'","uci set firewall.demo_corte.proto='all'"];
 const fin=["uci commit firewall","/etc/init.d/firewall reload"];
 const del=["uci delete firewall.demo_corte","uci commit firewall","/etc/init.d/firewall reload","rm -f /tmp/demo/job /tmp/demo/pid"];
 if(m==='time'){const a=sd()+i,b=a+d;
  if(b>=86400)return null;
  return [...base,"uci set firewall.demo_corte.start_time='"+hms(a)+"'","uci set firewall.demo_corte.stop_time='"+hms(b)+"'","uci set firewall.demo_corte.utc_time='0'","uci set firewall.demo_corte.target='"+t+"'",...fin,"sleep "+i,"conntrack -F","sleep "+d,...del].join('\n')}
 return ["sleep "+i,...base,"uci set firewall.demo_corte.target='"+t+"'",...fin,"conntrack -F","sleep "+d,...del].join('\n')}
const ERR='# ERROR: el horario cruza la medianoche. Usa el metodo sleep o acorta el tiempo.';
const API={mode:null};
API.ready=(async()=>{try{const r=await fetch('cgi-bin/api.sh?a=status',{cache:'no-store'});const j=await r.json();API.mode=(j&&'estado' in j)?'real':'sim'}catch(e){API.mode='sim'}return API.mode})();
const get=()=>{try{return JSON.parse(localStorage.getItem(K))}catch(e){return null}};
API.status=async()=>{await API.ready;
 if(API.mode==='real')return (await fetch('cgi-bin/api.sh?a=status',{cache:'no-store'})).json();
 const j=get(),n=nowS(),d=new Date();let e='libre',ini=0,fin=0,regla=false;
 if(j&&n<j.fin+1){ini=j.ini;fin=j.fin;e=n<j.ini?'esperando':(n<j.fin?'cortando':'libre');regla=j.m==='time'?n<j.fin:(n>=j.ini&&n<j.fin)}
 return {now:n,hora:pad(d.getHours())+':'+pad(d.getMinutes())+':'+pad(d.getSeconds()),estado:e,inicio:ini,fin:fin,regla}};
API.preview=async(i,dur,m,t)=>{await API.ready;
 if(API.mode==='real')return (await fetch('cgi-bin/api.sh?a=preview&in='+i+'&dur='+dur+'&m='+m+'&t='+t,{cache:'no-store'})).text();
 return cmds(i,dur,m,t)||ERR};
API.reglas=async()=>{await API.ready;
 if(API.mode==='real')return (await fetch('cgi-bin/api.sh?a=reglas',{cache:'no-store'})).text();
 const s=await API.status();const d=new Date();
 let o='# '+s.hora+'  [SIMULACION] uci show firewall | grep demo_corte\n';
 if(s.regla){const j=get();o+="firewall.demo_corte=rule\nfirewall.demo_corte.name='Corte-demo'\nfirewall.demo_corte.src='lan'\nfirewall.demo_corte.dest='wan'\nfirewall.demo_corte.proto='all'\n";
  if(j.m==='time')o+="firewall.demo_corte.start_time='"+hms(j.sa)+"'\nfirewall.demo_corte.stop_time='"+hms(j.sb)+"'\n";
  o+="firewall.demo_corte.target='"+j.t+"'\n"}else o+='(ninguna: no hay regla de corte)\n';
 return o};
API.plan=async(pin,i,dur,m,t)=>{await API.ready;
 if(API.mode==='real')return (await fetch('cgi-bin/api.sh?a=plan&pin='+encodeURIComponent(pin)+'&in='+i+'&dur='+dur+'&m='+m+'&t='+t,{cache:'no-store'})).json();
 if(pin!==SIM_PIN)return {ok:false,msg:'PIN incorrecto'};
 if(dur<1||dur>86400)return {ok:false,msg:'Duracion fuera de rango (1-86400 s)'};
 if(m==='time'&&!cmds(i,dur,m,t))return {ok:false,msg:'El horario cruza la medianoche: usa el metodo sleep'};
 const n=nowS(),a=sd()+i;localStorage.setItem(K,JSON.stringify({ini:n+i,fin:n+i+dur,m,t:t==='DROP'?'DROP':'REJECT',sa:a,sb:a+dur}));
 return {ok:true,msg:'Programado (simulacion)',inicio:n+i,fin:n+i+dur}};
API.cancel=async(pin)=>{await API.ready;
 if(API.mode==='real')return (await fetch('cgi-bin/api.sh?a=cancel&pin='+encodeURIComponent(pin),{cache:'no-store'})).json();
 if(pin!==SIM_PIN)return {ok:false,msg:'PIN incorrecto'};
 localStorage.removeItem(K);return {ok:true,msg:'Cancelado (simulacion)'}};
API.banner=async(el)=>{const m=await API.ready;
 el.className='mode '+(m==='real'?'real':'sim');
 el.innerHTML=m==='real'?'<b>MODO REAL</b> · estás en OpenWrt: los cambios se escriben en el firewall del router.':'<b>MODO SIMULACIÓN</b> · estás en una página estática (GitHub): imita el comportamiento en tu navegador y <b>no toca ningún router</b>. La versión real corre en OpenWrt.'};
window.API=API;
})();
