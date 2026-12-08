const statsEl = document.getElementById("stats");
const sleepBtn = document.getElementById("sleep-now");
const timeoutBtns = document.querySelectorAll("#timeouts button");

function render(s) {
  statsEl.textContent = `${s.active} akt. / ${s.sleeping} uśp.`;
  for (const btn of timeoutBtns) {
    btn.classList.toggle("active", Number(btn.dataset.min) === s.idleMinutes);
  }
}

sleepBtn.addEventListener("click", async () => {
  const s = await browser.runtime.sendMessage({ type: "discard-now" });
  render(s);
});

for (const btn of timeoutBtns) {
  btn.addEventListener("click", async () => {
    const minutes = Number(btn.dataset.min);
    const s = await browser.runtime.sendMessage({ type: "set-idle", minutes });
    render(s);
  });
}

browser.runtime.sendMessage({ type: "stats" }).then(render);
