// Included only in the offline preview. This is not a Flutter build.
function sample(){
  const pane=el('section',null,'sample');
  pane.lang='en';
  pane.innerHTML='<h2>Reusable app button</h2><p>One component. Three variants. Consistent states.</p><small>PRIMARY / FILLED</small><button id="save">✓　Save changes</button><small>SECONDARY / OUTLINED</small><button id="peek">Preview</button><small>TEXT / COMPACT</small><button id="reset">Reset</button><button disabled>Unavailable</button><output aria-live="polite"><b>Ready</b><br>Preview clicks: <span>0</span></output>';
  $('stage').append(pane);
  const save=$('save'), reset=$('reset'), state=pane.querySelector('b'), counter=pane.querySelector('span');
  save.onclick=()=>{
    if(save.disabled)return;
    save.disabled=reset.disabled=true;
    save.textContent='Saving…';state.textContent='Saving';
    timer=setTimeout(()=>{
      save.disabled=reset.disabled=false;
      state.textContent='Saved';save.textContent='✓　Save changes';
    },1800);
  };
  $('peek').onclick=()=>counter.textContent=Number(counter.textContent)+1;
  reset.onclick=()=>{state.textContent='Ready';counter.textContent='0'};
}
