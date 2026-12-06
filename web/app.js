let send = null;
let state = null;
let cart = [];
let sent = "";
let selectedPlot = 0;
let lastPhase = "";
let chosen = [];
let sell = {};
let marketTouched = false;

const FOOD = ["chicken", "gathering", "hunting", "vegetables"];
const WOOD = ["householdWood", "importedWood", "lowWood", "highWood"];
const HELP = {
  ready: "Look at the new map and discuss.",
  park: "The park manager is creating the park. Wait.",
  activities: "Tap a plot and choose an activity for one family. Everyone sees your activities as you place them.",
  guard: "The forest guard is checking. Wait.",
  market: "Choose what you sell, what you buy and how many families get health and education. Everyone sees your choices.",
  results: "Here is what happened this decade.",
  ended: "The game is over."
};

const show = (text, kind = "info") => { byId("msg").className = kind; byId("msg").textContent = text; };

let restoreSent = false;

function join(name) {
  send = connectToGame(name, onMessage, ok => byId("connection").className = "dot " + (ok ? "on" : "off"));
  try { localStorage.setItem("dm.name", name); } catch (e) {}
  byId("login").classList.add("hidden");
  byId("game").classList.remove("hidden");
  byId("rulesBtn").classList.remove("hidden");
}

byId("login").addEventListener("submit", ev => {
  ev.preventDefault();
  const name = byId("name").value.trim();
  if (name.length < 2) return;
  join(name);
  wantRules = true;
});

let wantRules = false;
let newsRound = 0;
const slides = byId("slides");
let dots = [];
function slideIndex() { return Math.round(slides.scrollLeft / slides.clientWidth); }
function updateDots() {
  const i = slideIndex();
  dots.forEach((d, k) => d.classList.toggle("on", k === i));
  byId("rulesNext").textContent = i < dots.length - 1 ? "Next" : (slides.dataset.news ? "Got it" : "Start playing");
  byId("rulesBack").style.visibility = i === 0 ? "hidden" : "visible";
}
function showRules() {
  const round = (state && state.round) || 1;
  slides.dataset.news = "";
  slides.querySelectorAll(".slide").forEach(e => e.classList.toggle("hidden", e.id === "newsSlide" || +(e.dataset.from || 1) > round));
  slides.querySelectorAll(".slide [data-from]").forEach(e => e.classList.toggle("hidden", +e.dataset.from > round || +(e.dataset.until || 9) < round));
  const count = slides.querySelectorAll(".slide:not(.hidden)").length;
  byId("dots").innerHTML = "<i></i>".repeat(count);
  dots = [...byId("dots").querySelectorAll("i")];
  byId("rules").classList.remove("hidden");
  slides.scrollLeft = 0;
  updateDots();
}
function showNews(round) {
  slides.dataset.news = "1";
  slides.querySelectorAll(".slide").forEach(e => e.classList.toggle("hidden", e.id !== "newsSlide"));
  byId("newsSlide").innerHTML = `<span class="news-tag">New this round</span><h3>Round ${round}</h3>`
    + `<ul class="park">${NEWS[round].map(n => `<li>${n}</li>`).join("")}</ul>`;
  byId("dots").innerHTML = "<i></i>";
  dots = [...byId("dots").querySelectorAll("i")];
  byId("rules").classList.remove("hidden");
  slides.scrollLeft = 0;
  updateDots();
}
function hideRules() { byId("rules").classList.add("hidden"); }
slides.addEventListener("scroll", updateDots);
byId("rulesNext").onclick = () => slideIndex() === dots.length - 1 ? hideRules() : slides.scrollBy({ left: slides.clientWidth, behavior: "smooth" });
byId("rulesBack").onclick = () => slides.scrollBy({ left: -slides.clientWidth, behavior: "smooth" });
byId("rulesClose").onclick = hideRules;
byId("rulesBtn").onclick = showRules;

try { const saved = localStorage.getItem("dm.name"); if (saved) join(saved); } catch (e) {}

function onMessage(m) {
  if (m.type === "closed") {
    try { localStorage.removeItem("dm.name"); } catch (e) {}
    location.reload();
  }
  if (m.type === "rejected") {
    try { localStorage.removeItem("dm.name"); } catch (e) {}
    show("This name is already used by another phone.", "error");
  }
  if (m.type === "taken") {
    cart = cart.filter(c => !m.cards.some(t => t.plot === c.plot && t.code === c.code));
    sent = JSON.stringify(cardsToSend());
    show("Another team took this plot first.", "error");
    if (state) refresh();
  }
  if (m.type === "state") onState(m);
}

function restoreCard(c) {
  const option = (state.options || []).find(o => o.plot === c.plot && o.code === c.code) || { plot: c.plot, code: c.code, label: c.code, cost: 0 };
  const card = Object.assign({}, option, { permit: c.permit === true });
  if (card.permit) { card.cost += option.permit || 0; card.label += " (permit)"; }
  if (c.tree) { card.tree = c.tree; card.label += ` (${c.tree}-value tree)`; }
  if (c.code === "hunting") card.label = "Hunting (random)";
  return card;
}

function restoreSentChoices(s) {
  if (s.phase === "activities" && Array.isArray(s.sent) && s.sent.length) {
    cart = s.sent.map(restoreCard);
    sent = JSON.stringify(cardsToSend());
  }
  if (s.phase === "market" && s.sent && s.sent.sell) {
    Object.entries(s.sent.sell).forEach(([k, v]) => sell[k] = v);
    Object.entries(s.sent.buy || {}).forEach(([k, v]) => sell["buy" + k] = v);
    sell.health = s.sent.health || 0;
    restoreSent = true;
  }
}

function onState(s) {
  state = s;
  if (s.parkManager) { wantRules = false; newsRound = s.round; hideRules(); }
  byId("rulesBtn").classList.toggle("hidden", !!s.parkManager);
  if (wantRules) { wantRules = false; newsRound = s.round; showRules(); }
  if (s.phase === "activities" && NEWS[s.round] && s.round !== newsRound) { newsRound = s.round; showNews(s.round); }
  if (s.phase !== lastPhase) {
    cart = []; chosen = []; sell = {}; sent = ""; marketTouched = false; selectedPlot = 0; lastPhase = s.phase; show("");
    restoreSentChoices(s);
  }
  const team = s.community;
  byId("team").textContent = team ? team.color + " team" : (s.parkManager ? "Park manager" : "No team yet");
  byId("team").style.color = team ? teamColor(team.color) : "";
  byId("round").textContent = s.phase === "lobby" ? "" : `Round ${s.round} / ${s.maxRounds}` + (s.tourists ? ` · ${s.tourists} tourists` : "");
  byId("phase").textContent = phaseName(s);
  refresh();
}

function refresh() {
  if (state.parkManager) return renderParkManager();
  renderCounters(); renderBoard(); renderPanel();
}
function familiesLeft() { return state.community.families - cart.length; }
function cashLeft() { return state.community.cash - cart.reduce((sum, c) => sum + c.cost, 0); }
function price(n) { return n === 0 ? "free" : `${n} dobra${n > 1 ? "s" : ""}`; }
function total(list, stock) { return list.reduce((sum, k) => sum + (stock[k] || 0), 0); }

function renderCounters() {
  const t = state.community;
  if (!t) { byId("counters").innerHTML = ""; return; }
  const activities = state.phase === "activities";
  const free = activities ? familiesLeft() : t.families;
  byId("counters").innerHTML = [
    ["Families", `<span class="pawns">${"●".repeat(free)}<i>${"●".repeat(t.families - free)}</i></span>`],
    ["Cash", activities ? cashLeft() : t.cash],
    ["Debt", t.debt],
    ["Educated", t.educated]
  ].map(([k, v]) => `<div><span>${k}</span><b>${v}</b></div>`).join("");
}

function renderBoard() {
  const marks = {};
  cart.forEach(c => marks[c.plot] = ACTIVITY_LETTERS[c.code]);
  const mine = state.community ? state.community.color : "";
  drawBoard(byId("boardBox"), state.board, {
    marks,
    planned: (state.planned || []).filter(p => p.team !== mine),
    selectable: new Set((state.options || []).map(o => o.plot).concat(cart.map(c => c.plot))),
    selected: selectedPlot,
    onClick: c => { selectedPlot = c.id; refresh(); }
  });
}

function renderPanel() {
  const panel = byId("panel");
  if (!state.community) panel.innerHTML = "<p>Wait for the game master to put you in a team.</p>";
  else if (state.phase === "activities") renderActivities(panel);
  else if (state.phase === "market") renderMarket(panel);
  else if (state.phase === "results" || state.phase === "ended") renderResults(panel);
  else panel.innerHTML = `<p class="help">${state.phase === "ready" && state.round === 1 ? "The game master will start the round." : HELP[state.phase] || "Wait for the game master."}</p>`;
}


const NEWS = {
  2: [
    "A new family joins your community, and one more every round.",
    "Jobs open in town: moto-taxi (M) pays 1 dobra, skilled job (J) pays 4 dobras, for educated families only, 2 places.",
    "One player leaves their community to become the park manager."
  ],
  3: [
    "Your community now needs 2 wood each round.",
    "The park manager creates a park of 5 plots and decides what is forbidden inside.",
    "Cutting wood outside the park needs a permit. No permit on high plots.",
    "The forest guard checks one plot. Wood cut without the right is confiscated, and a fine can follow.",
    "3 tourists arrive. An eco-guide (E) needs a certificate from the park manager (1 dobra) and earns 3 dobras per tourist."
  ],
  4: [
    "A new family joins your community.",
    "The town grows onto the red community's farmland, with 2 more skilled jobs. Red gets another plot, and a new road is built.",
    "More tourists come: one more than were guided last round."
  ]
};

function share(value) {
  if (JSON.stringify(value) === sent) return;
  sent = JSON.stringify(value);
  send({ type: "submit", value });
}


function cardsToSend() {
  return cart.map(c => ({ plot: c.plot, code: c.code, permit: c.permit === true, tree: c.tree || "" }));
}

function huntingHtml(report) {
  const hunts = (report && report.hunting) || [];
  return hunts.length
    ? "<h2>Hunting</h2>" + hunts.map(h => `<p>Plot ${h.plot}: you hunted <b>${h.animals}</b> animal${h.animals === 1 ? "" : "s"}.</p>`).join("")
    : "";
}

function renderActivities(panel) {
  const plot = state.board.find(c => c.id === selectedPlot);
  const here = state.options.filter(o => o.plot === selectedPlot);
  const inTown = here.some(o => o.code === "motoTaxi");
  const placed = cart.map((c, i) => [c, i]).filter(([c]) => c.plot === selectedPlot);
  const can = cost => familiesLeft() > 0 && cashLeft() >= cost;
  const why = cost => familiesLeft() === 0 ? "no family left" : `needs ${price(cost)}`;
  const button = (attrs, label, cost) => `<button class="option" ${attrs} ${can(cost) ? "" : "disabled"}>
    <span>${label}</span><small>${can(cost) ? price(cost) : why(cost)}</small></button>`;
  let html = `<p class="help">${HELP.activities}</p>`;
  if (plot) {
    const trees = plot.low + plot.high;
    html += `<h2>Plot ${plot.id} · ${COVER_NAMES[plot.cover] || ""}${trees ? ` · ${trees} tree${trees > 1 ? "s" : ""}` : ""}${plot.elevation ? ` · +${plot.elevation}` : ""}</h2>`;
    html += placed.map(([c, i]) => `<div class="placed"><b>${c.label}</b> (${price(c.cost)}) <button data-remove="${i}">Remove</button></div>`).join("");
    const hasGuide = placed.some(([c]) => c.code === "ecoGuide");
    const hasMain = placed.some(([c]) => c.code !== "ecoGuide");
    const shown = inTown ? here : here.filter(o => o.code === "ecoGuide" ? !hasGuide : !hasMain);
    if (shown.length || !placed.length) {
      html += shown.map(o => o.code === "hunting"
        ? `<div class="option">Hunting – the number of animals is random <small>${price(o.cost)}</small><div class="choices">
            <button data-hunt ${can(o.cost) ? "" : "disabled"}>Randomize</button></div></div>`
        : variants(o, plot).map(v => button(
            `data-code="${o.code}" data-tree="${v.tree}"` + (v.permit ? ` data-permit="${o.permit}"` : ""),
            v.label, o.cost + (v.permit ? o.permit : 0))).join("")).join("")
        || "<p>Nothing your team can do here.</p>";
    }
  }
  html += `<h2>Your activities (${cart.length})</h2>` + (cart.length
    ? "<ul class='cart'>" + cart.map((c, i) => `<li>${c.label} · plot ${c.plot} · ${price(c.cost)} <button data-remove="${i}">✕</button></li>`).join("") + "</ul>"
    : "<p>No activity yet.</p>");
  html += othersCardsHtml();
  html += permissionsHtml();
  panel.innerHTML = html;
  const add = card => { cart.push(card); share(cardsToSend()); refresh(); };
  panel.querySelectorAll("[data-remove]").forEach(b => b.onclick = () => { cart.splice(+b.dataset.remove, 1); share(cardsToSend()); refresh(); });
  panel.querySelectorAll("[data-code]").forEach(b => b.onclick = () => {
    const card = Object.assign({}, here.find(o => o.code === b.dataset.code), { permit: false });
    if (b.dataset.permit) { card.permit = true; card.cost += +b.dataset.permit; card.label += " (permit)"; }
    if (b.dataset.tree) { card.tree = b.dataset.tree; card.label += ` (${b.dataset.tree}-value tree)`; }
    add(card);
  });
  panel.querySelectorAll("[data-allow]").forEach(b => b.onclick = () =>
    send({ type: "permission", value: { team: b.dataset.allow, allow: b.dataset.on === "1" } }));
  panel.querySelectorAll("[data-hunt]").forEach(b => b.onclick = () => {
    const card = Object.assign({}, here.find(o => o.code === "hunting"), { permit: false });
    card.label = "Hunting (random)";
    add(card);
  });
}

function othersCardsHtml() {
  const mine = state.community.color;
  const others = (state.planned || []).filter(p => p.team !== mine);
  if (!others.length) return "<h2>Other teams</h2><p>No activity yet.</p>";
  return "<h2>Other teams</h2><ul class='cart'>" + others.map(p =>
    `<li><b style="color:${teamColor(p.team)}">${p.team}</b> · ${ACTIVITY_NAMES[p.code] || p.code} · plot ${p.plot}</li>`).join("") + "</ul>";
}

function othersOrdersHtml() {
  const mine = state.community.color;
  const others = (state.orders || []).filter(o => o.team !== mine);
  if (!others.length) return "<h2>Other teams</h2><p>No choice yet.</p>";
  const list = items => Object.entries(items || {}).filter(([, n]) => n > 0)
    .map(([k, n]) => `${n} ${RESOURCE_NAMES[k] || k}`).join(", ") || "nothing";
  return "<h2>Other teams</h2>" + others.map(o =>
    `<p><b style="color:${teamColor(o.team)}">${o.team}</b> · sells ${list(o.order.sell)} · buys ${list(o.order.buy)} · health ${o.order.health || 0}</p>`).join("");
}

function variants(o, plot) {
  const trees = o.code === "householdWood" && plot.low > 0 && plot.high > 0 ? ["low", "high"] : [""];
  const permits = o.permit === undefined ? [null] : [true, false];
  return trees.flatMap(tree => permits.map(permit => ({
    tree, permit: permit === true,
    label: o.label + (tree ? ` – ${tree}-value tree` : "") + (permit === null ? "" : permit ? " with permit" : " without permit")
  })));
}

function permissionsHtml() {
  const mine = state.community.color;
  const allowed = state.community.allowed || [];
  return `<h2>Your plots</h2><p class="help">Let another team play on your plots.</p>`
    + ["blue", "green", "red", "yellow"].filter(c => c !== mine).map(c => {
      const on = allowed.includes(c);
      return `<div class="row"><span style="color:${teamColor(c)}"><b>${c}</b> <small>${on ? "allowed" : "not allowed"}</small></span>
        <button data-allow="${c}" data-on="${on ? 0 : 1}">${on ? "Refuse" : "Allow"}</button></div>`;
    }).join("");
}

function renderMarket(panel) {
  const t = state.community;
  const items = Object.keys(state.prices).filter(k => k !== "cocoa" && t.stock[k] > 0);
  const health = sell.health || 0;
  const after = Object.assign({}, t.stock);
  items.forEach(k => after[k] -= sell[k] || 0);
  const buys = Object.keys(state.buyPrices || {});
  buys.forEach(k => after[k] = (after[k] || 0) + (sell["buy" + k] || 0));
  const income = t.cash + (t.stock.cocoa || 0) * state.prices.cocoa
    + items.reduce((sum, k) => sum + (sell[k] || 0) * state.prices[k], 0);
  const spent = buys.reduce((sum, k) => sum + (sell["buy" + k] || 0) * state.buyPrices[k], 0);
  const cash = income - spent;
  const food = total(FOOD, after);
  const wood = total(WOOD, after);
  const value = { sell: Object.fromEntries(items.map(k => [k, sell[k] || 0])),
    buy: Object.fromEntries(buys.map(k => [k, sell["buy" + k] || 0])), health };
  if (restoreSent) { sent = JSON.stringify(value); restoreSent = false; }
  const stepper = (key, max) => `<div class="stepper"><button data-step="${key}" data-by="-1" ${(sell[key] || 0) > 0 ? "" : "disabled"}>−</button>
    <b>${sell[key] || 0}</b><button data-step="${key}" data-by="1" ${(sell[key] || 0) < max ? "" : "disabled"}>+</button></div>`;
  panel.innerHTML = `
    <p class="help">${HELP.market}</p>
    <div class="needs">
      <div class="${food >= t.foodNeed ? "ok" : "short"}"><span>Food</span><b>${food} / ${t.foodNeed}</b></div>
      <div class="${wood >= t.woodNeed ? "ok" : "short"}"><span>Wood</span><b>${wood} / ${t.woodNeed}</b></div>
      <div><span>Cash after sales</span><b>${cash}</b></div>
    </div>
    ${huntingHtml(t.report)}
    ${t.stock.cocoa ? `<p>Your ${t.stock.cocoa} cocoa will be sold for ${t.stock.cocoa * state.prices.cocoa}.</p>` : ""}
    ${food < t.foodNeed || wood < t.woodNeed ? "<p class='warn'>What is missing will be bought automatically, with a loan if needed.</p>" : ""}
    <h2>Sell</h2>
    ${items.length ? items.map(k => `<div class="row"><span>${RESOURCE_NAMES[k]} <small>${t.stock[k]} in stock · ${price(state.prices[k])} each</small></span>
      ${stepper(k, t.stock[k])}</div>`).join("") : "<p>Nothing else to sell.</p>"}
    <h2>Buy</h2>
    ${buys.map(k => `<div class="row"><span>${RESOURCE_NAMES[k]} <small>${price(state.buyPrices[k])} each</small></span>
      ${stepper("buy" + k, (sell["buy" + k] || 0) + Math.floor(cash / state.buyPrices[k]))}</div>`).join("")}
    <h2>Health and education</h2>
    <div class="row"><span>Families <small>1 dobra each, only if the needs are met</small></span>${stepper("health", t.families)}</div>
    ${othersOrdersHtml()}`;
  panel.querySelectorAll("[data-step]").forEach(b => b.onclick = () => {
    sell[b.dataset.step] = (sell[b.dataset.step] || 0) + +b.dataset.by;
    marketTouched = true;
    renderMarket(panel);
  });
  if (marketTouched) share(value);
}

function renderResults(panel) {
  const r = state.community.report;
  panel.innerHTML = `
    <h2>${state.phase === "ended" ? "Game over" : "Results"}</h2>
    <div class="needs">
      <div class="${r.needsMet ? "ok" : "short"}"><span>Needs</span><b>${r.needsMet ? "met ✔" : "not met ✘"}</b></div>
      <div><span>Loan</span><b>${r.loan ? "yes" : "no"}</b></div>
      <div><span>Health and education</span><b>${r.health || 0}</b></div>
    </div>
    ${r.controlled ? "<p class='warn'><b>The forest guard caught you: wood confiscated.</b></p>" : ""}
    ${huntingHtml(r)}
    <table>${Object.entries(state.community.stock).filter(([, v]) => v > 0)
      .map(([k, v]) => `<tr><td>${RESOURCE_NAMES[k]}</td><td>${v}</td></tr>`).join("")}</table>`;
}

const PARK_RULES = { hunting: "Hunting", gathering: "Gathering", householdWood: "Household wood", commercialWood: "Commercial wood" };

function renderParkManager() {
  const pm = state.parkManager;
  const guarding = state.phase === "guard";
  const allowed = new Set(state.board.filter(c => pm.canCreatePark
    ? c.cover !== "X" && c.cover !== "U"
    : guarding && (c.activity === "householdWood" || c.activity === "commercialWood")).map(c => c.id));
  const max = pm.canCreatePark ? 5 : 1;
  byId("counters").innerHTML = `<div><span>Caught this decade</span><b>${pm.caught}</b></div>`;
  const marks = {};
  chosen.forEach(id => marks[id] = pm.canCreatePark ? "P" : "G");
  drawBoard(byId("boardBox"), state.board, {
    marks, selectable: allowed,
    onClick: c => {
      if (!allowed.has(c.id)) return;
      chosen = chosen.includes(c.id) ? chosen.filter(id => id !== c.id) : chosen.concat([c.id]).slice(-max);
      renderParkManager();
    }
  });
  const panel = byId("panel");
  if (pm.canCreatePark) {
    panel.innerHTML = `<h2>Create the park</h2>
      <p class="help">Tap 5 plots, adjacent or not (${chosen.length} / 5 chosen), then choose what is forbidden inside.</p>
      ${Object.entries(PARK_RULES).map(([code, name]) => `<label class="check"><input type="checkbox" data-rule="${code}"> ${name} forbidden</label>`).join("")}
      <button id="send" class="primary" ${chosen.length === 5 ? "" : "disabled"}>Create the park</button>
      ${certificatesHtml(pm)}`;
    byId("send").onclick = () => {
      send({ type: "submit", value: { park: chosen, forbidden: [...panel.querySelectorAll("[data-rule]:checked")].map(i => i.dataset.rule) } });
      show("Park created.", "ok");
    };
    bindCertificates(panel);
  } else if (guarding) {
    panel.innerHTML = `<h2>Forest guard</h2>
      <p class="help">Tap one plot with logging (W = household wood, L = commercial wood). Without permit, or against the park rules, the wood is confiscated.</p>
      <label>Fine <input type="number" id="fine" min="0" max="10" value="0"></label>
      <button id="send" class="primary" ${chosen.length ? "" : "disabled"}>Send the guard</button>`;
    byId("send").onclick = () => {
      send({ type: "submit", value: { guard: chosen[0], fine: +byId("fine").value || 0 } });
      show("Sent. You can change until the game master moves on.", "ok");
    };
  } else {
    panel.innerHTML = state.round < 3
      ? "<p class='help'>You are the park manager. You no longer play with your community. You will create the park at the start of round 3.</p>"
      : `<p>Forbidden in the park: ${pm.forbidden.map(code => PARK_RULES[code]).join(", ") || "nothing"}.</p><p class="help">Wait for the game master.</p>`
        + certificatesHtml(pm);
    bindCertificates(panel);
  }
}

function certificatesHtml(pm) {
  if (!pm.canCertify) return "";
  return `<h2>Eco-guide certificates (${pm.certificatesLeft} left)</h2>
    <p class="help">1 dobra each, paid by the team. Prefer teams that invested in health and education.</p>
    ${pm.teams.map(t => `<div class="row"><span style="color:${teamColor(t.color)}"><b>${t.color}</b>
      <small>${t.educated} educated · ${t.cash} dobras · ${t.certificates} certificate${t.certificates === 1 ? "" : "s"}</small></span>
      <button data-certify="${t.color}" ${pm.certificatesLeft > 0 && t.cash >= 1 ? "" : "disabled"}>Give</button></div>`).join("")}`;
}

function bindCertificates(panel) {
  panel.querySelectorAll("[data-certify]").forEach(b => b.onclick = () => {
    send({ type: "submit", value: { certify: b.dataset.certify } });
    show(`Certificate given to the ${b.dataset.certify} team.`, "ok");
  });
}