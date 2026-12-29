{{flutter_js}}
{{flutter_build_config}}

// All examples in a release use the same Flutter SDK and local CanvasKit.
window.addEventListener('flutter-first-frame', () => {
  window.dailyReady = true;
  if (window.parent !== window) window.parent.postMessage('daily-ready', location.origin);
}, {once:true});
_flutter.loader.load({
  config: {
    entrypointBaseUrl: document.baseURI,
    canvasKitBaseUrl: new URL('../../engine/canvaskit/', document.baseURI).href
  }
});
