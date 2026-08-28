"use strict";

const COLORS = ["red", "yellow", "green", "blue"];
const SYMBOL_LABEL = {
  skip: "⦸",
  reverse: "⇄",
  draw2: "+2",
  wild: "★",
  wild4: "+4",
};

const BOT_NAMES = ["Ava", "Ben", "Cleo"];

let state = null;

function createDeck() {
  const deck = [];
  for (const color of COLORS) {
    deck.push({ color, value: "0" });
    for (let n = 1; n <= 9; n++) {
      deck.push({ color, value: String(n) });
      deck.push({ color, value: String(n) });
    }
    for (const action of ["skip", "reverse", "draw2"]) {
      deck.push({ color, value: action });
      deck.push({ color, value: action });
    }
  }
  for (let i = 0; i < 4; i++) {
    deck.push({ color: "wild", value: "wild" });
    deck.push({ color: "wild", value: "wild4" });
  }
  return deck;
}

function shuffle(arr) {
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

function cardLabel(card) {
  return SYMBOL_LABEL[card.value] || card.value;
}

function isWild(card) {
  return card.color === "wild";
}

function isAction(card) {
  return ["skip", "reverse", "draw2", "wild", "wild4"].includes(card.value);
}

function canPlay(card, topCard, currentColor) {
  if (isWild(card)) return true;
  if (card.color === currentColor) return true;
  if (card.value === topCard.value) return true;
  return false;
}

function newGame() {
  const deck = shuffle(createDeck());
  const players = [
    { id: 0, name: "You", isHuman: true, hand: [] },
    { id: 1, name: BOT_NAMES[0], isHuman: false, hand: [] },
    { id: 2, name: BOT_NAMES[1], isHuman: false, hand: [] },
    { id: 3, name: BOT_NAMES[2], isHuman: false, hand: [] },
  ];

  for (let r = 0; r < 7; r++) {
    for (const p of players) {
      p.hand.push(deck.pop());
    }
  }

  let discard = [];
  let firstCard = deck.pop();
  while (isWild(firstCard) && firstCard.value === "wild4") {
    // reshuffle wild4 back in to avoid an unfair opening
    deck.unshift(firstCard);
    shuffle(deck);
    firstCard = deck.pop();
  }
  discard.push(firstCard);

  state = {
    deck,
    discard,
    players,
    currentPlayer: 0,
    direction: 1,
    currentColor: isWild(firstCard) ? COLORS[Math.floor(Math.random() * 4)] : firstCard.color,
    pendingColorChoice: false,
    winner: null,
    unoDeclared: new Set(),
    logMessages: [],
    drawnCardPlayable: false,
    pendingUnoWindow: false,
  };

  applyOpeningCardEffect(firstCard);
  log(`New game started. Opening card: ${firstCard.color} ${cardLabel(firstCard)}.`);
  render();
  maybeRunBotTurn();
}

function applyOpeningCardEffect(card) {
  if (card.value === "skip") {
    state.currentPlayer = nextPlayerIndex(state.currentPlayer);
    log("Opening card skips the first player.");
  } else if (card.value === "reverse") {
    state.direction = -1;
    state.currentPlayer = state.players.length - 1;
    log("Play starts in reverse order.");
  } else if (card.value === "draw2") {
    const first = state.players[0];
    drawCards(first, 2);
    log(`${first.name} draws 2 from the opening card and is skipped.`);
    state.currentPlayer = nextPlayerIndex(state.currentPlayer);
  }
}

function nextPlayerIndex(from) {
  const n = state.players.length;
  return (from + state.direction + n) % n;
}

function drawCards(player, count) {
  for (let i = 0; i < count; i++) {
    if (state.deck.length === 0) reshuffleDiscardIntoDeck();
    if (state.deck.length === 0) break;
    player.hand.push(state.deck.pop());
  }
}

function reshuffleDiscardIntoDeck() {
  if (state.discard.length <= 1) return;
  const top = state.discard.pop();
  state.deck = shuffle(state.discard);
  state.discard = [top];
  log("Deck reshuffled from discard pile.");
}

function topCard() {
  return state.discard[state.discard.length - 1];
}

function log(msg) {
  if (!msg) return;
  state.logMessages.unshift(msg);
  state.logMessages = state.logMessages.slice(0, 4);
}

function checkWin(player) {
  if (player.hand.length === 0) {
    state.winner = player;
    return true;
  }
  return false;
}

function playCard(playerIndex, cardIndex, chosenColor) {
  const player = state.players[playerIndex];
  const card = player.hand[cardIndex];
  if (!card) return false;
  if (!canPlay(card, topCard(), state.currentColor)) return false;

  player.hand.splice(cardIndex, 1);
  state.discard.push(card);
  state.unoDeclared.delete(playerIndex);

  if (isWild(card)) {
    state.currentColor = chosenColor || autoPickColor(player);
  } else {
    state.currentColor = card.color;
  }

  log(`${player.name} played ${card.color === "wild" ? "" : card.color + " "}${cardLabel(card)}.`);

  if (checkWin(player)) {
    return true;
  }

  if (player.hand.length === 1) {
    if (player.isHuman) {
      state.pendingUnoWindow = true;
    } else {
      state.unoDeclared.add(playerIndex);
    }
  }

  applyCardEffect(card, playerIndex);
  return true;
}

function autoPickColor(player) {
  const counts = { red: 0, yellow: 0, green: 0, blue: 0 };
  for (const c of player.hand) {
    if (counts[c.color] !== undefined) counts[c.color]++;
  }
  let best = COLORS[0];
  for (const c of COLORS) if (counts[c] > counts[best]) best = c;
  return best;
}

function applyCardEffect(card, playerIndex) {
  if (state.winner) return;

  if (card.value === "reverse") {
    state.direction *= -1;
    log("Direction reversed.");
  }

  let next = nextPlayerIndex(playerIndex);

  if (card.value === "skip") {
    log(`${state.players[next].name} is skipped.`);
    next = nextPlayerIndex(next);
  } else if (card.value === "draw2") {
    const victim = state.players[next];
    drawCards(victim, 2);
    log(`${victim.name} draws 2 and is skipped.`);
    next = nextPlayerIndex(next);
  } else if (card.value === "wild4") {
    const victim = state.players[next];
    drawCards(victim, 4);
    log(`${victim.name} draws 4 and is skipped.`);
    next = nextPlayerIndex(next);
  }

  state.currentPlayer = next;
}

function humanPlayCard(cardIndex) {
  if (state.winner || state.currentPlayer !== 0) return;
  const card = state.players[0].hand[cardIndex];
  if (!card) return;
  if (!canPlay(card, topCard(), state.currentColor)) return;

  if (isWild(card)) {
    openColorModal((chosenColor) => {
      finalizeHumanPlay(cardIndex, chosenColor);
    });
  } else {
    finalizeHumanPlay(cardIndex, null);
  }
}

function finalizeHumanPlay(cardIndex, chosenColor) {
  state.drawnCardPlayable = false;
  playCard(0, cardIndex, chosenColor);
  render();
  if (!state.winner) {
    afterTurnAdvance();
  }
}

function humanDraw() {
  if (state.winner || state.currentPlayer !== 0) return;
  drawCards(state.players[0], 1);
  const drawn = state.players[0].hand[state.players[0].hand.length - 1];
  log(`You drew a card.`);
  if (drawn && canPlay(drawn, topCard(), state.currentColor)) {
    state.drawnCardPlayable = true;
    render();
  } else {
    render();
    setTimeout(() => {
      advanceTurn();
    }, 400);
  }
}

function humanPassAfterDraw() {
  state.drawnCardPlayable = false;
  advanceTurn();
}

function declareUno() {
  if (state.pendingUnoWindow) {
    state.pendingUnoWindow = false;
    state.unoDeclared.add(0);
    log("You called UNO!");
    render();
  }
}

function advanceTurn() {
  state.drawnCardPlayable = false;
  state.currentPlayer = nextPlayerIndex(state.currentPlayer);
  afterTurnAdvance();
}

function afterTurnAdvance() {
  render();
  maybeRunBotTurn();
}

function checkUnoPenaltyOnTurnStart() {
  if (state.pendingUnoWindow) {
    drawCards(state.players[0], 2);
    log("You forgot to say UNO! Draw 2 penalty.");
    state.pendingUnoWindow = false;
  }
}

function openColorModal(callback) {
  const modal = document.getElementById("color-modal");
  modal.classList.remove("hidden");
  const buttons = modal.querySelectorAll(".color-choice");
  const handler = (e) => {
    const color = e.currentTarget.dataset.color;
    modal.classList.add("hidden");
    buttons.forEach((b) => b.removeEventListener("click", handler));
    callback(color);
  };
  buttons.forEach((b) => b.addEventListener("click", handler));
}

function maybeRunBotTurn() {
  if (state.winner) {
    render();
    return;
  }
  const player = state.players[state.currentPlayer];
  if (player.isHuman) {
    checkUnoPenaltyOnTurnStart();
    render();
    return;
  }
  setTimeout(() => runBotTurn(), 700);
}

function runBotTurn() {
  if (state.winner) return;
  const idx = state.currentPlayer;
  const player = state.players[idx];

  const playableIndices = player.hand
    .map((c, i) => ({ c, i }))
    .filter(({ c }) => canPlay(c, topCard(), state.currentColor));

  if (playableIndices.length === 0) {
    drawCards(player, 1);
    log(`${player.name} draws a card.`);
    const drawnCard = player.hand[player.hand.length - 1];
    let played = false;
    if (drawnCard && canPlay(drawnCard, topCard(), state.currentColor)) {
      const cardIndex = player.hand.length - 1;
      const chosenColor = isWild(drawnCard) ? autoPickColor(player) : null;
      playCard(idx, cardIndex, chosenColor);
      played = true;
    }
    render();
    if (!state.winner) {
      setTimeout(() => {
        if (!played) {
          state.currentPlayer = nextPlayerIndex(state.currentPlayer);
        }
        render();
        maybeRunBotTurn();
      }, 500);
    }
    return;
  }

  // simple strategy: prefer action cards, then highest-count color, avoid breaking wild too early
  playableIndices.sort((a, b) => {
    const aScore = isAction(a.c) ? 1 : 0;
    const bScore = isAction(b.c) ? 1 : 0;
    return bScore - aScore;
  });
  const chosen = playableIndices[0];
  const chosenColor = isWild(chosen.c) ? autoPickColor(player) : null;

  playCard(idx, chosen.i, chosenColor);
  render();

  if (!state.winner) {
    setTimeout(() => maybeRunBotTurn(), 500);
  }
}

// ---------- Rendering ----------

function render() {
  renderTopbar();
  renderBots();
  renderPiles();
  renderLog();
  renderPlayerHand();
  renderUnoButton();
  renderOverlay();
}

function renderTopbar() {
  const dirEl = document.getElementById("direction-indicator");
  dirEl.classList.toggle("reversed", state.direction === -1);
}

function renderBots() {
  const row = document.getElementById("bot-row");
  row.innerHTML = "";
  for (let i = 1; i < state.players.length; i++) {
    const p = state.players[i];
    const div = document.createElement("div");
    div.className = "bot" + (state.currentPlayer === i && !state.winner ? " active-turn" : "");
    const backs = Array.from({ length: Math.min(p.hand.length, 7) })
      .map(() => `<div class="card-back"></div>`)
      .join("");
    div.innerHTML = `
      <div class="bot-name">${p.name}</div>
      <div class="bot-cards">${backs}</div>
      <div class="count">${p.hand.length} card${p.hand.length === 1 ? "" : "s"}</div>
      ${state.unoDeclared.has(i) ? '<div class="uno-flag">UNO!</div>' : ""}
    `;
    row.appendChild(div);
  }
}

function renderPiles() {
  const drawPile = document.getElementById("draw-pile");
  const drawCount = document.getElementById("draw-count");
  drawCount.textContent = state.deck.length;
  drawPile.classList.toggle("disabled", state.currentPlayer !== 0 || !!state.winner);
  drawPile.title = state.drawnCardPlayable ? "Click to pass (keep the drawn card)" : "Draw a card";

  const discardPile = document.getElementById("discard-pile");
  discardPile.innerHTML = "";
  const top = topCard();
  discardPile.appendChild(makeCardElement(top, false));

  const colorIndicator = document.getElementById("current-color-indicator");
  colorIndicator.style.background = colorToHex(state.currentColor);
}

function colorToHex(color) {
  switch (color) {
    case "red": return "#e53935";
    case "yellow": return "#fdd835";
    case "green": return "#43a047";
    case "blue": return "#1e88e5";
    default: return "#888";
  }
}

function renderLog() {
  const log = document.getElementById("log");
  log.innerHTML = state.logMessages.map((m) => `<div>${escapeHtml(m)}</div>`).join("");
}

function escapeHtml(s) {
  const div = document.createElement("div");
  div.textContent = s;
  return div.innerHTML;
}

function makeCardElement(card, interactive) {
  const el = document.createElement("div");
  el.className = `card ${card.color}`;
  el.dataset.label = cardLabel(card);
  el.textContent = cardLabel(card);
  return el;
}

function renderPlayerHand() {
  const hand = document.getElementById("player-hand");
  hand.innerHTML = "";
  const player = state.players[0];
  const isMyTurn = state.currentPlayer === 0 && !state.winner;

  player.hand.forEach((card, i) => {
    const el = makeCardElement(card, true);
    const playable = isMyTurn && canPlay(card, topCard(), state.currentColor) && !state.drawnCardPlayable;
    const isDrawnPlayable = isMyTurn && state.drawnCardPlayable && i === player.hand.length - 1;

    if (isMyTurn && (playable || isDrawnPlayable)) {
      el.classList.add("playable");
      el.addEventListener("click", () => humanPlayCard(i));
    } else {
      el.classList.add("unplayable");
    }
    hand.appendChild(el);
  });

  const drawPile = document.getElementById("draw-pile");
  drawPile.onclick = () => {
    if (state.currentPlayer === 0 && !state.winner && !state.drawnCardPlayable) {
      humanDraw();
    } else if (state.drawnCardPlayable) {
      humanPassAfterDraw();
    }
  };
}

function renderUnoButton() {
  const btn = document.getElementById("uno-btn");
  if (state.pendingUnoWindow) {
    btn.classList.remove("hidden");
  } else {
    btn.classList.add("hidden");
  }
}

function renderOverlay() {
  const overlay = document.getElementById("overlay");
  if (state.winner) {
    overlay.classList.remove("hidden");
    document.getElementById("overlay-title").textContent = state.winner.isHuman
      ? "You win!"
      : `${state.winner.name} wins!`;
    document.getElementById("overlay-text").textContent = state.winner.isHuman
      ? "Great game! Play again?"
      : "Better luck next time.";
  } else {
    overlay.classList.add("hidden");
  }
}

// ---------- Init ----------

document.addEventListener("DOMContentLoaded", () => {
  document.getElementById("new-game-btn").addEventListener("click", newGame);
  document.getElementById("overlay-btn").addEventListener("click", newGame);
  document.getElementById("uno-btn").addEventListener("click", declareUno);
  newGame();
});
