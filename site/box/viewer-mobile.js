// Shared by the 3D viewer pages. Loaded after each page's own script, so `camera` and `host` already exist.
(() => {
  if (matchMedia('(pointer: coarse)').matches) {
    const hint = document.querySelector('.hint');
    if (hint) hint.textContent = 'Drag to turn · pinch to zoom · two fingers to move';
  }
  // In a tall, narrow view, zoom out enough that the sides of the model are not cut off.
  const fit = () => {
    if (!host.clientWidth || !host.clientHeight) return;
    camera.zoom = Math.min(1, host.clientWidth / host.clientHeight);
    camera.updateProjectionMatrix();
  };
  new ResizeObserver(fit).observe(host);
  fit();
})();
