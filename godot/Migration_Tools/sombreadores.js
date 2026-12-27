// Pasa los sombreadores de la versión web (GLSL ES 3.00) al lenguaje de sombreado de Godot. Uso: node sombreadores.js
const fs = require('fs'), path = require('path'), R = path.join(__dirname, '../..'), D = path.join(R, 'godot/Godot_Project/shaders/compo');
const S = new Function(fs.readFileSync(path.join(R, 'js/gfx/sombreadores.js'), 'utf8') + ';return Sombreadores')();
fs.mkdirSync(D, { recursive: true });
const unif = s => s.replace(/uniform\s+(\w+)\s+([^;]+);/g, (_, t, l) => l.split(/,(?![^[]*\])/).map(n => `uniform ${t} ${n.trim()}${t === 'sampler2D' ? ` : filter_${n.trim() === 'uMap' ? 'nearest' : 'linear'}, repeat_disable` : ''};`).join('\n') + '\n');
const base = s => s.replace(/#version.*\n/, '').replace(/precision [^;]+;/g, '').replace(/const float TAU=[^;]+;/, '').replace(/vec2\(i&1,i>>1\)/g, 'vec2(float(i&1),float(i>>1))');
// Desajustes entre los dos lenguajes, uno a uno
const PARCHE = {
  luz: [[/in vec2 vP; flat in vec4 vA,vB,vC;/, ''], [/float\(uPq>1\)/g, '(uPq>1?1.:0.)']],
  final: [[/float\(uPq>1\)/g, '(uPq>1?1.:0.)'], [/vec2 f=vec2\(gl_FragCoord\.x,uSize\.y-gl_FragCoord\.y\)/, 'vec2 f=FC'], [/k\*-w\.w\*1\.6/, 'k*(-w.w)*1.6']],
};
const pon = (k, t) => { fs.writeFileSync(path.join(D, k + '.gdshader'), t.replace(/[ \t]+\n/g, '\n')); };
fs.writeFileSync(path.join(D, 'comun.gdshaderinc'), base(S.comun).trim() + '\n');
for (const k in S) {
  if (['vs', 'comun', 'luzV', 'luz'].includes(k)) continue; let s = base(S[k]); for (const [a, b] of PARCHE[k] || []) s = s.replace(a, b);
  const dos = /location=1/.test(s); s = s.replace(/layout\(location=\d\)\s*/g, '').replace(/out vec4 (\w+);/g, '');
  const cuerpo = (sal) => unif(s).replace(/gl_FragCoord\.xy/g, 'FC').replace(/void main\(\)\{/, `void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 ${dos ? 'o0,o1' : 'o'};`).replace(/\}\s*$/, ` COLOR=${sal}; }\n`);
  const cab = `shader_type canvas_item;\nrender_mode unshaded, blend_disabled;\n// Sale de «${k}» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)\n#include "comun.gdshaderinc"\nuniform vec2 uMia; // tamaño de este destino\n`;
  if (dos) { pon(k, cab + cuerpo('o0')); pon(k + '_dir', cab + cuerpo('o1')); } else pon(k, cab + cuerpo('o'));
}
// Las luces van en lote (MultiMesh): los datos de cada una salen de una textura de tres columnas. La mezcla es aditiva, así que el color va dividido por su alfa
{ let s = base(S.luz).replace(PARCHE.luz[0][0], '').replace(/layout\(location=\d\)\s*out vec4 \w+;/g, '');
  const f = sal => `shader_type canvas_item;\nrender_mode unshaded, blend_add;\n// Sale de «luz» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)\n#include "comun.gdshaderinc"\nuniform vec2 uSize;\nuniform vec2 uMia;\nuniform sampler2D uLuces : filter_nearest, repeat_disable;\nvarying vec2 vP;\nvarying flat vec4 vA;\nvarying flat vec4 vB;\nvarying flat vec4 vC;\n`
    + unif(s).replace(/void main\(\)\{/, `void vertex(){ vA=texelFetch(uLuces,ivec2(0,INSTANCE_ID),0); vB=texelFetch(uLuces,ivec2(1,INSTANCE_ID),0); vC=texelFetch(uLuces,ivec2(2,INSTANCE_ID),0); vP=vA.xy+VERTEX*vA.z; VERTEX=vP/uSize*uMia; }\nvoid fragment(){ vec4 o0,o1; `).replace(/gl_FragCoord\.xy/g, '(vP/uSize*uMia)').replace(/\}\s*$/, ` ${sal} }\n`);
  pon('luz', f('float al=max(sqrt(o0.a),.03); COLOR=vec4(o0.rgb/al,al);')); pon('luz_dir', f('float al=max(sqrt(o1.w),.03); COLOR=vec4(o1.rgb/al,al);')); }
// «subir» sumaba sobre su propio destino; aquí recibe los dos y los suma
pon('subir', fs.readFileSync(path.join(D, 'subir.gdshader'), 'utf8').replace('uniform float uK;', 'uniform float uK;\nuniform sampler2D uMas : filter_linear, repeat_disable;').replace('COLOR=o;', 'o.rgb+=texture(uMas,v).rgb; COLOR=o;'));
console.log(fs.readdirSync(D).length, 'archivos');
