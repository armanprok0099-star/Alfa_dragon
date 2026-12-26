const CACHE = "alfa-dragon-shell-v109-local-module-photos-20261226-1";
const VERSIONED_SHELL = [
  "./",
  "./luminous-refresh.css?v=20261225-12",
  "./quality-overrides.css?v=20261225-readable-panel-7",
  "./index.html",
  "./styles.css?v=alfa-dragon-workspace-20261225-24",
  "./products-mobile.css?v=alfa-dragon-workspace-20261225-24",
  "./visual-system.css?v=alfa-dragon-workspace-20261225-24",
  "./design-system.css?v=alfa-dragon-workspace-20261225-24",
  "./professional-layout.css?v=alfa-dragon-executive-20261225-6",
  "./app.js?v=alfa-dragon-workspace-20261225-30",
  "./products-mobile.js?v=alfa-dragon-workspace-20261225-28",
  "./manifest.webmanifest",
  "./icon.svg",
  "./assets/taj.svg",
  "./assets/alfa.svg",
  "./assets/growth.svg",
  "./assets/smart.svg",
  "./assets/crm.svg",
  "./assets/history.svg",
  "./assets/newvisit.svg",
  "./assets/products.svg",
  "./assets/sales.svg",
  "./assets/missions.svg",
  "./assets/reports.svg",
  "./assets/accounts.svg",
  "./assets/opportunities.svg",
  "./assets/requirements.svg",
  "./assets/evidence.svg",
  "./assets/suppliers.svg",
  "./assets/quotes.svg",
  "./assets/proposals.svg",
  "./assets/followups.svg",
  "./assets/analytics.svg",
  "./assets/health.svg",
  "./assets/fitness.svg",
  "./assets/routine.svg",
  "./assets/finance.svg",
  "./assets/learning.svg",
  "./assets/habits.svg",
  "./assets/overview.svg",
  "./assets/cross_analysis.svg",
  "./assets/risks.svg",
  "./assets/priorities.svg",
  "./assets/default.svg",
  "./assets/login-future.svg",
];
const OPTIONAL_PHOTO_ASSETS = [
  "./assets/photos/taj.webp",
  "./assets/photos/alfa.webp",
  "./assets/photos/growth.webp",
  "./assets/photos/smart.webp",
  "./assets/photos/crm.webp",
  "./assets/photos/history.webp",
  "./assets/photos/newvisit.webp",
  "./assets/photos/products.webp",
  "./assets/photos/sales.webp",
  "./assets/photos/missions.webp",
  "./assets/photos/reports.webp",
  "./assets/photos/accounts.webp",
  "./assets/photos/opportunities.webp",
  "./assets/photos/requirements.webp",
  "./assets/photos/evidence.webp",
  "./assets/photos/suppliers.webp",
  "./assets/photos/quotes.webp",
  "./assets/photos/proposals.webp",
  "./assets/photos/followups.webp",
  "./assets/photos/analytics.webp",
  "./assets/photos/health.webp",
  "./assets/photos/fitness.webp",
  "./assets/photos/routine.webp",
  "./assets/photos/finance.webp",
  "./assets/photos/learning.webp",
  "./assets/photos/habits.webp",
  "./assets/photos/overview.webp",
  "./assets/photos/cross_analysis.webp",
  "./assets/photos/risks.webp",
  "./assets/photos/priorities.webp",
];

self.addEventListener("install", (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    await cache.addAll(VERSIONED_SHELL);
    await Promise.all(OPTIONAL_PHOTO_ASSETS.map(asset => cache.add(asset).catch(() => null)));
  })());
  self.skipWaiting();
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys().then(keys => Promise.all(
      keys.filter(key => key.startsWith("alfa-dragon-shell-") && key !== CACHE)
        .map(key => caches.delete(key))
    ))
  );
  self.clients.claim();
});

self.addEventListener("fetch", (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== "GET" || url.origin !== self.location.origin) return;

  // Always prefer the current deployment. Cache is only an offline fallback.
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    try {
      const response = await fetch(request, { cache: "no-store" });
      if (response && response.ok) await cache.put(request, response.clone());
      return response;
    } catch (error) {
      const cached = await cache.match(request);
      if (cached) return cached;
      if (request.mode === "navigate") {
        const fallback = await cache.match(new URL("./index.html", self.registration.scope).href);
        if (fallback) return fallback;
      }
      throw error;
    }
  })());
});

self.addEventListener("push",event=>{
  let payload={};
  try{payload=event.data?event.data.json():{};}catch(_){payload={body:event.data?.text?.()||""};}
  const title=payload.title||"ALFA DRAGON";
  const options={
    body:payload.body||"اعلان جدید در سامانه ثبت شده است.",
    icon:"./icon.svg",badge:"./icon.svg",tag:payload.tag||"alfa-dragon-notification",
    data:payload.data||{url:payload.url||"./"}
  };
  event.waitUntil(self.registration.showNotification(title,options));
});
self.addEventListener("notificationclick",event=>{
  event.notification.close();
  const target=new URL(event.notification.data?.url||"./",self.registration.scope).href;
  event.waitUntil(self.clients.matchAll({type:"window",includeUncontrolled:true}).then(clients=>{
    const existing=clients.find(client=>client.url===target);
    if(existing)return existing.focus();
    return self.clients.openWindow(target);
  }));
});
