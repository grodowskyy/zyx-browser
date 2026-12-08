const DEFAULT_IDLE_MINUTES = 10;
const ALARM_NAME = "zyx-eco-check";
const lastActive = new Map();

function isSleepable(tab) {
  if (!tab || tab.active || tab.pinned || tab.audible || tab.discarded) return false;
  if (!tab.url) return false;
  return !tab.url.startsWith("about:") && !tab.url.startsWith("moz-extension:");
}

async function getIdleMinutes() {
  const res = await browser.storage.local.get({ idleMinutes: DEFAULT_IDLE_MINUTES });
  return Number(res.idleMinutes);
}

async function sleepIdleTabs(forceAll) {
  const idleMinutes = await getIdleMinutes();
  if (!forceAll && (!idleMinutes || idleMinutes <= 0)) return 0;

  const cutoff = Date.now() - idleMinutes * 60_000;
  const tabs = await browser.tabs.query({});
  const toDiscard = [];

  for (const tab of tabs) {
    if (!isSleepable(tab)) continue;
    const seen = lastActive.get(tab.id) ?? tab.lastAccessed ?? Date.now();
    if (forceAll || seen <= cutoff) {
      toDiscard.push(tab.id);
    }
  }

  if (toDiscard.length === 0) return 0;
  await browser.tabs.discard(toDiscard);
  return toDiscard.length;
}

async function getStats() {
  const tabs = await browser.tabs.query({});
  const idleMinutes = await getIdleMinutes();
  let sleeping = 0;
  for (const tab of tabs) {
    if (tab.discarded) sleeping++;
  }
  return {
    total: tabs.length,
    active: tabs.length - sleeping,
    sleeping,
    idleMinutes
  };
}

async function seedTabs() {
  const now = Date.now();
  const tabs = await browser.tabs.query({});
  for (const tab of tabs) {
    if (!lastActive.has(tab.id)) {
      lastActive.set(tab.id, tab.lastAccessed ?? now);
    }
  }
}

browser.tabs.onActivated.addListener(({ tabId }) => {
  lastActive.set(tabId, Date.now());
});

browser.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
  if (tab.active || changeInfo.status === "complete") {
    lastActive.set(tabId, Date.now());
  }
});

browser.tabs.onRemoved.addListener((tabId) => {
  lastActive.delete(tabId);
});

browser.alarms.onAlarm.addListener((alarm) => {
  if (alarm.name === ALARM_NAME) {
    sleepIdleTabs(false);
  }
});

browser.runtime.onMessage.addListener((msg) => {
  if (!msg || !msg.type) return;

  if (msg.type === "stats") {
    return getStats();
  }
  if (msg.type === "discard-now") {
    return sleepIdleTabs(true).then(() => getStats());
  }
  if (msg.type === "set-idle") {
    const minutes = Math.max(0, Number(msg.minutes) || 0);
    return browser.storage.local.set({ idleMinutes: minutes }).then(() => getStats());
  }
});

browser.alarms.create(ALARM_NAME, { periodInMinutes: 1 });
seedTabs();
