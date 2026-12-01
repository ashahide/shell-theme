// Tests for js/shell-theme.js (#1). The script is a plain browser script,
// so it runs here in a vm sandbox with a minimal fake document: enough to
// capture its keydown listener and see where it would navigate.
// Run with: node --test js/
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import vm from "node:vm";

const SOURCE = readFileSync(new URL("./shell-theme.js", import.meta.url), "utf8");

// load runs the script against a fake page with nine nav tabs and,
// unless crt is false, a CRT checkbox. It returns the keydown handler,
// the CRT checkbox and a record of navigations and CRT clicks.
function load({ crt = true } = {}) {
  const listeners = {};
  const record = { href: null, crtClicks: 0 };
  const crtBox = crt ? {
    tagName: "INPUT", type: "checkbox", checked: false, isContentEditable: false,
    addEventListener() {}, click() { record.crtClicks++; },
  } : null;
  const nav = Array.from({ length: 9 }, (_, i) => ({ href: `/tab-${i + 1}/` }));
  const document = {
    documentElement: { dataset: {}, classList: { add() {} } },
    getElementById: (id) => (id === "crt-toggle" ? crtBox : null),
    querySelectorAll: (sel) => (sel === ".site-header nav a" ? nav : []),
    addEventListener: (type, fn) => { listeners[type] = fn; },
  };
  const storage = { getItem: () => null, setItem() {}, removeItem() {} };
  const location = {};
  Object.defineProperty(location, "href", { set: (v) => { record.href = v; }, get: () => record.href });
  vm.runInNewContext(SOURCE, { document, localStorage: storage, sessionStorage: storage, location });
  return { keydown: listeners.keydown, crtBox, record };
}

// press sends a key with focus on target and reports what happened.
function press(page, key, target) {
  let prevented = false;
  page.record.href = null;
  page.record.crtClicks = 0;
  page.keydown({ key, target, defaultPrevented: false, ctrlKey: false, metaKey: false, altKey: false, preventDefault() { prevented = true; } });
  return { href: page.record.href, crtClicks: page.record.crtClicks, prevented };
}

const el = (tagName, extra = {}) => ({ tagName, type: extra.type ?? "", isContentEditable: false, ...extra });

test("number keys go to the Nth nav tab from the page", () => {
  const page = load();
  assert.deepEqual(press(page, "3", el("BODY")), { href: "/tab-3/", crtClicks: 0, prevented: true });
  assert.deepEqual(press(page, "9", el("A")), { href: "/tab-9/", crtClicks: 0, prevented: true });
  // A button that isn't in a form is page chrome, not input.
  assert.deepEqual(press(page, "2", el("BUTTON", { closest: () => null })), { href: "/tab-2/", crtClicks: 0, prevented: true });
});

// #1: a number key on a focused form control belongs to that control (a
// 0-10 rating made of radios, a checkbox list), never to navigation.
for (const [name, target] of [
  ["a radio button", el("INPUT", { type: "radio" })],
  ["a checkbox", el("INPUT", { type: "checkbox" })],
  ["a text input", el("INPUT", { type: "text" })],
  ["a number input", el("INPUT", { type: "number" })],
  ["a range slider", el("INPUT", { type: "range" })],
  ["a textarea", el("TEXTAREA")],
  ["a select", el("SELECT")],
  ["an editable element", el("DIV", { isContentEditable: true })],
  // Anything inside a form belongs to it too, e.g. toggle buttons used as
  // chips: leaving mid-form on a stray digit loses the user's input.
  ["a button inside a form", el("BUTTON", { closest: (sel) => (sel.split(",").map((s) => s.trim()).includes("form") ? {} : null) })],
  ["a link inside a form", el("A", { closest: (sel) => (sel.split(",").map((s) => s.trim()).includes("form") ? {} : null) })],
]) {
  test(`number keys and "c" do nothing while ${name} has focus`, () => {
    const page = load();
    for (const key of ["1", "6", "9", "c"]) {
      assert.deepEqual(press(page, key, target), { href: null, crtClicks: 0, prevented: false }, `${key} on ${name}`);
    }
  });
}

test("the CRT checkbox itself still takes the shortcuts", () => {
  const page = load();
  assert.deepEqual(press(page, "c", page.crtBox), { href: null, crtClicks: 1, prevented: true });
  assert.deepEqual(press(page, "2", page.crtBox), { href: "/tab-2/", crtClicks: 0, prevented: true });
});

test("modified keys and other keys are left alone", () => {
  const page = load();
  let prevented = false;
  page.keydown({ key: "1", target: el("BODY"), defaultPrevented: false, ctrlKey: true, metaKey: false, altKey: false, preventDefault() { prevented = true; } });
  assert.equal(page.record.href, null);
  assert.equal(prevented, false);
  assert.deepEqual(press(page, "0", el("BODY")), { href: null, crtClicks: 0, prevented: false });
  assert.deepEqual(press(page, "x", el("BODY")), { href: null, crtClicks: 0, prevented: false });
});

test('"c" toggles CRT mode from the page, and does nothing without a CRT toggle', () => {
  assert.deepEqual(press(load(), "c", el("BODY")), { href: null, crtClicks: 1, prevented: true });
  assert.deepEqual(press(load({ crt: false }), "c", el("BODY")), { href: null, crtClicks: 0, prevented: false });
});
