// shell-theme.js: optional enhancements. Pages work fully without it.
//  - Remembers CRT mode (the footer checkbox) across pages.
//  - Keyboard shortcuts: 1-9 jump to the Nth nav tab, "c" toggles CRT mode.
//  - Marks the typed Welcome intro as seen for this session so it doesn't replay.
(() => {
  const root = document.documentElement;
  const crt = document.getElementById("crt-toggle");
  const store = (k, v) => { try { v === null ? localStorage.removeItem(k) : localStorage.setItem(k, v); } catch (_) {} };

  if (crt) {
    crt.checked = root.dataset.crt === "on";
    crt.addEventListener("change", () => {
      root.dataset.crt = crt.checked ? "on" : "off";
      store("crt", crt.checked ? "on" : null);
    });
  }

  try { sessionStorage.setItem("typed", "1"); } catch (_) {}

  const nav = [...document.querySelectorAll(".site-header nav a")];
  document.addEventListener("keydown", (e) => {
    if (e.defaultPrevented || e.ctrlKey || e.metaKey || e.altKey) return;
    const t = e.target;
    // A key pressed on a form control, or on anything inside a form (such
    // as toggle buttons used as chips), belongs to it: typing, or choosing
    // in a radio group such as a 0-10 rating; leaving mid-form would lose
    // the input (#1). The CRT toggle is the one control that keeps the
    // shortcuts, so "c" still works on it.
    if (t !== crt && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.closest?.("form"))) return;
    if (/^[1-9]$/.test(e.key) && nav[e.key - 1]) {
      e.preventDefault();
      location.href = nav[e.key - 1].href;
    } else if (e.key === "c" && crt) {
      e.preventDefault();
      crt.click();
    }
  });
})();
