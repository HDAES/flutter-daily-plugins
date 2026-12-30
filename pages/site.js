'use strict';
const $ = id => document.getElementById(id);
const {items, repo, preview} = JSON.parse($('data').textContent);
const icons = {
  external:'M6 18 18 6M7 6h11v11', left:'M20 12H4m7-7-7 7 7 7',
  arrow:'M4 12h16m-7-7 7 7-7 7', code:'m7 7-5 5 5 5m10-10 5 5-5 5M14 4l-4 16',
  search:'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0Zm-2 5 6 6',
  sort:'M3 6h11M3 11h8M3 16h5m10-11v15m-4-4 4 4 4-4',
  '界面组件':'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z',
  '表单输入':'M4 4h16v16H4zM8 9h8M8 14h5',
  '列表交互':'M3 5h1M3 12h1M3 19h1M9 5h12M9 12h12M9 19h12',
  '数据与网络':'M21 6a9 3 0 1 1-18 0 9 3 0 1 1 18 0ZM3 6v12a9 3 0 0 0 18 0V6M3 12a9 3 0 0 0 18 0',
  '系统能力':'M5 2h14v20H5zM10 18h4M9 5h6',
  '应用架构':'m12 2 10 5-10 5L2 7ZM2 12l10 5 10-5M2 17l10 5 10-5',
  '021':'M9 17H5a3 3 0 0 1-3-3V7a3 3 0 0 1 3-3h14a3 3 0 0 1 3 3v5M7 9h6m-1 3 3 10 2-4 4-2z',
  '020':'M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0ZM2 12h20M12 2C6 7 6 17 12 22c6-5 6-15 0-20Z',
  '019':'M2 8q10-9 20 0M5 12q7-6 14 0M8 16q4-4 8 0M12 20h.01',
  '018':'M3 6h14l-3-3m3 3-3 3M21 18H7l3 3m-3-3 3-3',
  '017':'M20 15A9 9 0 0 1 9 3a9 9 0 1 0 11 12ZM17 3v6m-3-3h6',
  '016':'M2 12h5l3-9 4 18 3-9h5',
  '014':'M4 11a8 8 0 1 1 1 6m-1-6V5m0 6h6m2-4v5l3 2',
  '013':'M3 10a9 9 0 0 1 16-4l2 3m0-6v6h-6M21 14a9 9 0 0 1-16 4l-2-3m0 6v-6h6',
  '010':'M10 4 2 12l8 8m10-16-8 8 8 8',
  '004':'M9 9h12v12H9zM5 15H3V3h12v2',
  '003':'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0Zm-2 5 6 6'
};
const colors = {
  '界面组件':['#1066df','#e6f1ff'],'表单输入':['#b24529','#ffefe8'],
  '列表交互':['#aa386e','#fceaf4'],'数据与网络':['#007d72','#def8f1'],
  '系统能力':['#9a5a04','#fff2d7'],'应用架构':['#7344ce','#f0ebff']
};
function icon(key) {
  return '<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="'+icons[key]+'"/></svg>';
}
function el(tag, value, className) {
  const node = document.createElement(tag);
  if(value) node.textContent = value;
  if(className) node.className = className;
  return node;
}
function link(url, label, glyph, external=true) {
  const a=el('a',label);
  a.href=url;
  if(external){a.target='_blank';a.rel='noopener';}
  if(glyph) a.insertAdjacentHTML(glyph==='code'?'afterbegin':'beforeend',icon(glyph));
  return a;
}
document.querySelectorAll('[data-i]').forEach(s=>s.innerHTML=icon(s.dataset.i));
$('repo').href=repo;
$('about').href=repo+'#readme';
$('contribute').href=repo+'/blob/main/CONTRIBUTING.md';
$('issues').href=repo+'/issues/new/choose';
$('total').textContent=items.length;
$('bar').style.width=Math.min(100,items.length)+'%';
let category='全部', descending=true;
const groups=[...new Set(['全部',...items.map(d=>d.category)])];
for(const group of groups) {
  const button=el('button',group);
  button.onclick=()=>{category=group;render()};
  $('groups').append(button);
}
function available(d){return d.live || (preview && d.id==='021')}
function card(d) {
  const box=el('article'), head=el('div',null,'meta'), tile=el('span',null,'tile');
  const [ink,paper]=colors[d.category]||colors['界面组件'];
  tile.innerHTML=icon(icons[d.id]?d.id:(Object.hasOwn(colors,d.category)?d.category:'code'));
  box.style.setProperty('--ink',ink);
  box.style.setProperty('--paper',paper);
  box.id='item-'+d.id;
  head.append(tile,el('b','DAY '+d.id),el('small',d.category));
  const actions=el('div',null,'actions');
  actions.append(link(d.source,'源码','code'));
  if(available(d)) actions.append(link('#day='+d.id,d.live?'在线体验':'交互预览','arrow',false));
  else actions.append(link(d.doc,'阅读说明','external'));
  box.append(head,el('h3',d.title),el('p',d.hint),actions);
  return box;
}
function render(){
  const q=$('query').value.toLowerCase().trim().replace(/^day\s*(?=\d)/,'');
  const list=items.filter(d=>(category==='全部'||d.category===category)&&
    (!$('available').checked||available(d))&&
    (q.match(/^\d{1,3}$/)?d.id===q.padStart(3,'0'):
    [d.id,d.title,d.en,d.dir,d.category,d.hint].join(' ').toLowerCase().includes(q)));
  if(!descending) list.reverse();
  for(const b of $('groups').children) b.setAttribute('aria-pressed',String(b.textContent===category));
  $('count').textContent=list.length;
  $('order').lastElementChild.textContent=descending?'最新优先':'最早优先';
  $('empty').hidden=list.length>0;
  $('cards').replaceChildren(...list.map(card));
}
$('query').oninput=$('available').onchange=render;
$('order').onclick=()=>{descending=!descending;render()};
$('clear').onclick=()=>{category='全部';$('query').value='';$('available').checked=false;render();$('query').focus()};
let timer,previous,scroll=0;
function route(){
  clearTimeout(timer);
  $('stage').replaceChildren();
  const d=items.find(item=>location.hash==='#day='+item.id && available(item));
  if(!d){
    const wasOpen=!$('viewer').hidden;
    $('viewer').hidden=true;$('home').hidden=false;
    document.title='Flutter 百日挑战 · Flutter Daily';
    if(wasOpen){window.scrollTo(0,scroll);previous?.focus({preventScroll:true})}
    return;
  }
  scroll=window.scrollY;previous=document.activeElement;
  $('viewer').hidden=false;$('home').hidden=true;
  $('title').textContent='Day '+d.id+' · '+d.title;
  document.title=$('title').textContent+' · Flutter Daily';
  $('source').href=d.source;
  $('full').hidden=!d.live;
  $('notice').textContent=(d.live?'':'HTML 交互预览，未加载 Flutter 引擎。')+d.hint;
  $('back').focus();
  if(!d.live){sample();return}
  const frame=el('iframe');
  frame.title=d.title;
  frame.src=$('full').href='./demo/'+d.id+'/';
  if(d.id==='004') frame.allow='clipboard-write';
  $('stage').append(frame);
  const slow=el('div','正在加载 Flutter…');
  slow.id='slow';slow.setAttribute('role','status');
  $('stage').append(slow);
  timer=setTimeout(()=>{slow.textContent='加载时间较长，可尝试独立打开或查看源码。';slow.onclick=()=>slow.remove()},20000);
}
window.addEventListener('message',e=>{
  if(e.origin===location.origin && e.source===$('stage').querySelector('iframe')?.contentWindow && e.data==='daily-ready'){
    clearTimeout(timer);$('slow')?.remove();
  }
});
$('back').onclick=()=>{history.replaceState(null,'',location.href.split('#')[0]);route()};
addEventListener('hashchange',route);
addEventListener('keydown',e=>{if(e.key==='Escape'&&!$('viewer').hidden)$('back').click()});
render();route();
