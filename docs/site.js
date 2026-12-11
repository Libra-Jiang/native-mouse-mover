'use strict';

// Visual explanation only: this page never controls the user's real cursor.
const demoButton = document.querySelector('#demo-button');
const idleValue = document.querySelector('#idle-value');
const idleMeter = document.querySelector('#idle-meter');
const desktop = document.querySelector('.desktop');
const menuState = document.querySelector('#demo-menu-state');
const announcement = document.querySelector('#demo-announcement');
let demoFrame;
let demoTimer;
let demoRunning = false;
function resetDemo() {
  cancelAnimationFrame(demoFrame);
  clearTimeout(demoTimer);
  demoRunning = false;
  demoButton.disabled = false;
  demoButton.innerHTML = '<span aria-hidden="true">▷</span> 体验一次轻移';
  idleValue.textContent = '00';
  idleMeter.style.width = '0%';
  desktop.classList.remove('moved');
  menuState.textContent = 'Running · waiting for idle';
}
demoButton.addEventListener('click', () => {
  if (demoRunning) return;
  resetDemo();
  demoRunning = true;
  demoButton.disabled = true;
  demoButton.textContent = '正在演示…';
  announcement.textContent = '开始演示，将 60 秒空闲压缩为 3 秒。';
  const start = performance.now();
  function draw(now) {
    const progress = Math.min(1, (now - start) / 3000);
    idleValue.textContent = String(Math.floor(progress * 60)).padStart(2, '0');
    idleMeter.style.width = `${progress * 100}%`;
    if (progress < 1) {
      demoFrame = requestAnimationFrame(draw);
    } else {
      desktop.classList.add('moved');
      menuState.textContent = 'Running · just moved 1 px';
      demoButton.textContent = '轻移完成 ✓';
      announcement.textContent = '演示完成：空闲 60 秒后，鼠标轻移 1 像素。图中位移放大，仅作示意。';
      demoTimer = setTimeout(resetDemo, 2300);
    }
  }
  demoFrame = requestAnimationFrame(draw);
});
document.addEventListener('visibilitychange', () => { if (document.hidden) resetDemo(); });

// GitHub is the source of truth. On failure, links keep pointing to Releases.
const repo = 'Libra-Jiang/native-mouse-mover';
const controller = new AbortController();
const requestTimeout = setTimeout(() => controller.abort(), 6000);
fetch(`https://api.github.com/repos/${repo}/releases/latest`, { signal: controller.signal })
  .then(response => {
    if (!response.ok) throw new Error('Release unavailable');
    return response.json();
  })
  .then(release => {
    const asset = release.assets?.find(item => item.name === 'NativeMouseMover-arm64.zip');
    const prefix = `https://github.com/${repo}/releases/download/`;
    if (!asset || typeof asset.browser_download_url !== 'string' || !asset.browser_download_url.startsWith(prefix)) return;
    for (const link of document.querySelectorAll('.download-link')) link.href = asset.browser_download_url;
    document.querySelector('#release-status').textContent = `${release.tag_name} · ${(asset.size / 1024).toFixed(0)} KB · ZIP 下载`;
  })
  .catch(() => {})
  .finally(() => clearTimeout(requestTimeout));
