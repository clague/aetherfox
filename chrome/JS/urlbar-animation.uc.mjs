// ==UserScript==
// @name        urlbar-animation
// @description Scale the floating urlbar and results popover together via one rAF clock
// @include     main
// @ignorecache
// ==/UserScript==

(() => {
  const DURATION = 180;
  const START_SCALE = 0.95;

  let raf = 0;

  function clear(root, urlbar, view) {
    urlbar.style.scale = "";
    view.style.scale = "";
    view.style.translate = "";
    root.style.removeProperty("--aether-panel-scale");
  }

  function stop(root, urlbar, view) {
    if (raf) cancelAnimationFrame(raf);
    raf = 0;
    clear(root, urlbar, view);
  }

  function updateHeight(root, view) {
    root.style.setProperty("--aether-view-height", `${view.offsetHeight}px`);
  }

  function play(root, urlbar, view) {
    stop(root, urlbar, view);
    updateHeight(root, view);
    root.style.setProperty("--aether-panel-scale", String(START_SCALE));
    urlbar.style.scale = String(START_SCALE);
    view.style.scale = String(START_SCALE);
    view.style.translate = `0 ${48 * (START_SCALE - 1)}px`;

    const t0 = performance.now();
    const frame = (now) => {
      const p = Math.min(1, (now - t0) / DURATION);
      const e = 1 - (1 - p) ** 3;
      const s = START_SCALE + (1 - START_SCALE) * e;
      root.style.setProperty("--aether-panel-scale", String(s));
      urlbar.style.scale = String(s);
      view.style.scale = String(s);
      view.style.translate = `0 ${48 * (s - 1)}px`;
      if (p < 1) {
        raf = requestAnimationFrame(frame);
      } else {
        raf = 0;
        clear(root, urlbar, view);
      }
    };
    raf = requestAnimationFrame(frame);
  }

  function init() {
    const urlbar = document.getElementById("urlbar");
    const view = urlbar?.querySelector(".urlbarView");
    if (!urlbar || !view) {
      setTimeout(init, 200);
      return;
    }

    const root = document.documentElement;
    urlbar.style.transformOrigin = "50% 0";
    view.style.transformOrigin = "50% 0";

    new ResizeObserver(() => updateHeight(root, view)).observe(view);

    new MutationObserver(() => {
      if (urlbar.hasAttribute("open")) {
        play(root, urlbar, view);
      } else {
        stop(root, urlbar, view);
      }
    }).observe(urlbar, { attributes: true, attributeFilter: ["open"] });
  }

  init();
})();
