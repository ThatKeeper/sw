// Un bot juega con los controles reales. Salas con entradas al azar, o un jefe cuatro veces:
//   node tests/navegador/bot.js fuzz 0 4      (parte 0 de 4)
//   node tests/navegador/bot.js boss cuervo   (cuervo, horror, custodio)
const [mode,a1,n]=process.argv.slice(2);
require('./comun')(async (p, errs) => {const r=await p.evaluate(async([mode,a1,n])=>{
 Render.frame=()=>{};Render.tick=()=>{};Game.loop=()=>{};const log=[];Camp.start(1);Talk.live=false;Game.setMode('play');
 const all=['w_carabina','w_recortada','w_fusil','h_lazo','h_mascara','h_abismo','h_salto','sabe_cipriano'];
 const talk=()=>{let k=0;while(Game.mode==='talk'&&k++<300)Talk.asking?Talk.pick(0):Talk.tap();if(Game.mode==='menu')Menus.close()};
 const K=c=>Input.press(c),U=c=>Input.release(c);let hits=0;const h0=Player.prototype.hurt;Player.prototype.hurt=function(...a){const r=h0.apply(this,a);if(r)hits++;return r};
 let aim={x:0,y:0};Game.mouse=()=>aim;
 function drive(t){const p=Game.player,I=Input;const foes=Game.enemies.filter(e=>!e.dead&&!e.under&&!e.asleep&&e.kind!=='dummy');foes.sort((a,b)=>Math.hypot(a.x-p.x,a.y-p.y)-Math.hypot(b.x-p.x,b.y-p.y));const e=foes[0];if(e){aim={x:e.x,y:e.y-e.h*.6+(Math.random()-.5)*14};}else aim={x:p.x+100,y:p.y-18};
  U('KeyA');U('KeyD');U('Space');U('ShiftLeft');U('KeyR');
  if(e){const d=e.x-p.x,ad=Math.abs(d);if(ad<130)K(d>0&&p.x>90?'KeyA':'KeyD');else if(ad>240)K(d>0?'KeyD':'KeyA');const danger=Game.shots.some(s=>!s.mine&&Math.hypot(s.x-p.x,s.y-p.y+13)<46)||(ad<60&&/Up|windup|lunge|charge|swing/.test(e.st));if(danger&&Math.random()<.35){Math.random()<.5?K('ShiftLeft'):K('Space')}if(e.broken>0){K(d>0?'KeyD':'KeyA');Input.hit.KeyF=true}
   if(p.hp<p.maxHp*.45&&Math.random()<.2)Input.hit.KeyG=true;}
  const g=p.gun;if(g.kind==='revolver'){if(g.loaded===0||(g.state==='open'&&g.loaded<6)){if(g.state==='closed'){K('KeyR')}else if(g.state==='latched'){}else if(g.state==='open'){if(g.count(SPENT))Input.hit.KeyE=true;else if(g.since>g.seatMin+.02)Input.hit.Mouse2=true;}}else if(g.state==='open')K('KeyR');else if(e&&Math.random()<.5)Input.hit.Mouse0=true;}
 }
 const run=(sec,rnd)=>{const steps=sec*120;for(let i=0;i<steps;i++){if(Game.mode==='talk'||Game.mode==='menu')talk();if(Game.mode==='dead')return i/120;if(Game.mode!=='play')return i/120;
   if(!rnd&&!Game.enemies.some(e=>KINDS[e.kind].boss)&&i>600)return i/120;if(i%12===0){if(rnd){for(const k of ['KeyA','KeyD','Space','KeyS'])Math.random()<.3?K(k):U(k);for(const k of ['ShiftLeft','KeyE','KeyF','KeyV','KeyC','Mouse0','Mouse2','Digit1','Digit2','Digit3','Digit4','KeyR'])if(Math.random()<.12){U(k);K(k)}aim={x:Game.player.x+Math.random()*400-200,y:Game.player.y+Math.random()*200-130}}else drive(i/120)}
   Game.step(1/120);const p=Game.player;if(!isFinite(p.x+p.y+p.vx+p.vy)||p.x<-40||p.x>WORLD_W+40||p.y>WORLD_H+80){log.push('jugador fuera '+Camp.room.id+' '+[p.x,p.y]);return}
   for(const e of Game.enemies)if(!isFinite(e.x+e.y)||e.x<-60||e.x>WORLD_W+60||e.y<-250||(e.y>WORLD_H+70&&!e.dead)){log.push('enemigo fuera '+e.kind+' '+Camp.room.id+' '+[e.x|0,e.y|0]);e.dead=true}}return sec};
 if(mode==='fuzz'){const ids=Object.keys(ROOMS).filter((_,i)=>i%n==a1);Game.god=true;for(const id of ids){for(const f of all)Camp.S.flags[f]=1;Camp.gear();Camp.trans=null;Game.fighting=false;Camp.load(id,{x:120,y:200});try{run(14,true)}catch(e){log.push('EXC '+id+' '+e.stack.split('\n').slice(0,3).join('|'))}if(Game.shots.length>120||Camp.pools.length>20)log.push('acumula '+id+Game.shots.length)}return {salas:ids.length,log}}
 const B=Object.values(ROOMS).find(r=>r.boss&&r.boss.id===a1),out=[];for(let k=0;k<4;k++){delete Camp.S.flags['jefe_'+a1];Camp.S.flags['visto_'+a1]=1;for(const f of a1==='cuervo'?['w_recortada']:all)Camp.S.flags[f]=1;for(let q=0;q<(a1==='cuervo'?1:3);q++)Camp.S.flags['vida:x'+q]=1;if(a1!=='cuervo')Camp.S.up=['manos','brasa','cuero'];Camp.gear();Camp.refresh();Camp.trans=null;Game.fighting=false;Game.setMode('play');Game.player.dead=false;Camp.load(B.id,{x:(B.boss.from+2)*T,y:B.boss.r*T});hits=0;let t=0,e=Game.enemies.find(q=>q.kind===a1);try{t=run(150,false)}catch(x){log.push('EXC '+x.stack.split('\n').slice(0,3).join('|'))}out.push({t:t&&+t.toFixed(0),golpes:hits,hp:Math.round(Game.player.hp)+'/'+Game.player.maxHp,muerto:Game.player.dead,jefe:Math.round(e.hp)+'/'+e.maxHp,fase:e.phase})}return {out,log}
},[mode,a1,n]);console.log(JSON.stringify(r));if(r.log.length)errs.push(r.log.join('; '))})
