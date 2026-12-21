// Recorre la campaña entera a través de sus reglas: todas las salas, objetos, diálogos, emboscadas, jefes y encargos.
// Es un recorrido lógico (salta de sala en sala y no recibe daño): la parte física la cubre tests/alcance.test.js.
//   node tests/navegador/recorrido.js [0 = siempre la primera respuesta | 1 = la segunda siempre que la haya]
const pick=+(process.argv[2]||0);
require('./comun')(async (p, errs) => {const r=await p.evaluate(async pick=>{
 const log=[];Render.frame=()=>{};Render.tick=()=>{};Game.loop=()=>{};
 Camp.start(1);const talk=()=>{let n=0;while(Game.mode==='talk'&&n++<400){if(Talk.asking)Talk.pick(Math.min(pick===9?Talk.asking.length-1:pick,Talk.asking.length-1));else Talk.tap();}if(n>=400)log.push('BUCLE dialogo '+Talk.who+Camp.room.id);if(Game.mode==='menu')Menus.close();if(Game.mode==='menu')Menus.close();};
 const step=n=>{for(let i=0;i<n;i++){if(Game.mode==='talk'||Game.mode==='menu')talk();if(Game.mode==='play')Game.step(1/120);if(Game.mode==='fin')break;}};
 talk();Game.god=true;let kills=0;const pases=[];
 const slay=max=>{for(let k=0;k<max;k++){step(30);for(const e of [...Game.enemies])if(!e.dead&&!e.under&&!e.asleep&&!(e.rising>0)&&e.kind!=='dummy'){e.solid=true;if(e.kind==='custodio'||e.kind==='cuervo'||e.kind==='horror')e.damage(e.maxHp/14,{dir:-e.dir,fine:true,eye:true,blast:true});else e.damage(400,{dir:e.dir,blast:true});kills++;}if(!Game.fighting&&!Game.enemies.some(e=>e.kind!=='dummy'))break;}};
 const F=()=>Object.keys(Camp.S.flags).length+Camp.S.docs.length;let was=-1,pass=0,last=null;
 while(F()!==was&&pass<14){was=F();if(pass)pases.push({bajas:kills,plata:Camp.S.silver,almas:Camp.S.souls});pass++;
  for(const id in ROOMS){if(Game.mode==='fin')Finale.end();const R=ROOMS[id];Camp.trans=null;Game.fighting=false;Camp.load(id,{x:80,y:200});talk();Game.setMode('play');
   const A=R.amb;slay(20);if(A&&!Camp.one(A.id)&&Camp.has(A.cond)){Game.player.x=(A.from+A.to)/2*T;slay(60);if(!Camp.one(A.id))log.push('emboscada sin cerrar '+A.id+' vivos '+Game.enemies.map(e=>e.kind+Math.round(e.hp)+(e.under?'u':'')+e.st))}
   const B=R.boss;if(B&&!Camp.one('jefe_'+B.id)&&!(id==='nave'&&!Camp.one('nave'))){Game.player.x=(B.from+B.to)/2*T;Game.player.y=B.r*T;slay(240);step(400);talk();if(!Camp.one('jefe_'+B.id))log.push('jefe vivo '+B.id)}
   for(const o of [...World.objs]){if(o.k==='door'||!Camp.active(o))continue;if(id!==Camp.room.id)break;if(o.k==='spot'&&o.id==='f_final'){last=o;const other=Object.keys(ROOMS).every(k=>1);if(pass<8&&F()!==was)continue;}
    try{Camp.interact(o);talk();}catch(e){log.push('EXC '+o.k+' '+o.id+' '+e.message)}if(Game.mode==='fin'){log.push('FIN en pase '+pass+': '+$('finStats').textContent);Finale.end();step(200);break;}slay(30);step(20);talk();}
   if(Camp.timer)log.push('temporizador en '+id);if(id==='seis'&&Camp.has('q_campana&!q_campana_ok')){Game.ringBell(1);for(let w=0;w<40&&!Camp.one('q_campana_ok');w++)slay(30),step(300);}
  }}
 const S=Camp.S,all=MISSIONS.map(m=>m.id+(Missions.done(m)?'':' PENDIENTE paso '+Missions.step(m)));
 const objs=[];for(const R of Object.values(ROOMS))for(const o of Rooms.parse(R.obj))if((o[0]==='doc'&&!S.docs.includes(o[1]))||(['chest','item','spot','lever','lock'].includes(o[0])&&!S.flags[o[1]]))objs.push(R.id+':'+o[1]);
 return {log,pass,pases,kills,all,objs,plata:S.silver,almas:S.souls,costes:Object.values(UPGRADES).reduce((a,u)=>a+u.cost,0),mods:Object.values(MODS).reduce((a,u)=>a+u.cost,0),piezas:Camp.count('pieza:'),hp:Camp.maxHp,pct:Camp.percent(),flags:Object.keys(S.flags).filter(f=>/^(fin|f_|jefe|h_|w_|k_)/.test(f)).join(' '),news:0}
},pick);console.log(JSON.stringify(r,null,1));if(!r.flags.includes('fin'))errs.push('no llega al final');if(r.log.some(l=>!/^(FIN|temporizador)/.test(l)))errs.push(r.log.join('; '));if(pick===0&&(r.objs.length||r.all.some(m=>m.includes('PENDIENTE'))))errs.push('queda contenido sin completar')})
