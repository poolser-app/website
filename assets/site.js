// Sparse eye blinks after the entrance, only while the page is visible and motion is allowed.
(() => {
  const eyes = document.querySelector('.crest-eyes');
  if (!eyes) return;
  const reduce = matchMedia('(prefers-reduced-motion: reduce)');
  let timer = 0;
  const schedule = () => {
    clearTimeout(timer);
    if (reduce.matches || document.visibilityState !== 'visible') return;
    timer = setTimeout(() => {
      eyes.classList.add('blink');
      eyes.addEventListener('animationend', () => { eyes.classList.remove('blink'); schedule(); }, { once: true });
    }, 5000 + Math.random() * 7000);
  };
  // Settle after the entrance so later class changes never replay it.
  eyes.addEventListener('animationend', () => { eyes.classList.add('settled'); schedule(); }, { once: true });
  document.addEventListener('visibilitychange', schedule);
  reduce.addEventListener('change', schedule);
})();
