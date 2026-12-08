const ENGINES = {
  ddg: { name: "DuckDuckGo", url: "https://duckduckgo.com/?q=" },
  brave: { name: "Brave", url: "https://search.brave.com/search?q=" },
  startpage: { name: "Startpage", url: "https://www.startpage.com/sp/search?query=" }
};

const STORAGE_KEY = "zyx_engine";
const form = document.getElementById("search-form");
const input = document.getElementById("search-input");
const btns = document.querySelectorAll("#engines button");

function getEngine() {
  const saved = localStorage.getItem(STORAGE_KEY);
  return saved && ENGINES[saved] ? saved : "ddg";
}

function setEngine(id) {
  if (!ENGINES[id]) return;
  localStorage.setItem(STORAGE_KEY, id);
  input.setAttribute("placeholder", `Szukaj przez ${ENGINES[id].name}...`);
  for (const btn of btns) {
    btn.classList.toggle("active", btn.dataset.engine === id);
  }
}

for (const btn of btns) {
  btn.addEventListener("click", () => {
    setEngine(btn.dataset.engine);
    input.focus();
  });
}

form.addEventListener("submit", (e) => {
  e.preventDefault();
  const q = input.value.trim();
  if (!q) return;

  if (/^https?:\/\//i.test(q)) {
    window.location.assign(q);
    return;
  }

  const engine = ENGINES[getEngine()];
  window.location.assign(engine.url + encodeURIComponent(q));
});

document.addEventListener("keydown", (e) => {
  if (e.key === "/" && document.activeElement !== input) {
    e.preventDefault();
    input.focus();
  }
});

setEngine(getEngine());
