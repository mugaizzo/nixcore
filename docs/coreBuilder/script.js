// Theme switcher
const root = document.documentElement;
document.querySelectorAll(".theme-btn").forEach((btn) => {
  btn.addEventListener("click", () => {
    root.dataset.theme = btn.dataset.t;
    document
      .querySelectorAll(".theme-btn")
      .forEach((b) => b.classList.remove("active"));
    btn.classList.add("active");
    try {
      localStorage.setItem("nix-form-theme", btn.dataset.t);
    } catch (_) { }
  });
});
try {
  const saved = localStorage.getItem("nix-form-theme");
  if (saved) {
    root.dataset.theme = saved;
    document.querySelectorAll(".theme-btn").forEach((b) => {
      b.classList.toggle("active", b.dataset.t === saved);
    });
  }
} catch (_) { }

// Sync theme changes from other tabs/pages
window.addEventListener("storage", (e) => {
  if (e.key !== "nix-form-theme" || !e.newValue) return;
  root.dataset.theme = e.newValue;
  document.querySelectorAll(".theme-btn").forEach((b) => {
    b.classList.toggle("active", b.dataset.t === e.newValue);
  });
});

// Open5GS network functions
const open5gsNFs = [
  { name: "AMF", full: "Access & Mobility Management" },
  { name: "SMF", full: "Session Management" },
  { name: "UPF", full: "User Plane" },
  { name: "NRF", full: "NF Repository" },
  { name: "SCP", full: "Service Comm. Proxy" },
  { name: "SEPP", full: "Security Edge Protection" },
  { name: "AUSF", full: "Authentication Server" },
  { name: "UDM", full: "Unified Data Management" },
  { name: "UDR", full: "Unified Data Repository" },
  { name: "PCF", full: "Policy Control" },
  { name: "NSSF", full: "Network Slice Selection" },
  { name: "BSF", full: "Binding Support" },
  { name: "MME", full: "Mobility Management (4G)" },
  { name: "HSS", full: "Home Subscriber Server (4G)" },
  { name: "SGWC", full: "Serving GW Control (4G)" },
  { name: "SGWU", full: "Serving GW User (4G)" },
  { name: "PGWC", full: "PDN GW Control (4G)" },
  { name: "PGWU", full: "PDN GW User (4G)" },
  { name: "PCRF", full: "Policy & Charging Rules (4G)" },
];

// Build core NF state
const coreNFState = {};
open5gsNFs.forEach((nf) => {
  coreNFState[nf.name] = { visited: false, skipped: false };
});

// Per-NF form state: stores collected values after visiting
const coreNFValues = {};

// Single NF grid
const nfGrid = document.getElementById("nf-grid");
open5gsNFs.forEach((nf) => {
  const btn = document.createElement("button");
  btn.className = "nf-btn";
  btn.innerHTML = nf.name + '<span class="nf-sub">' + nf.full + "</span>";
  btn.addEventListener("click", () => {
    window.location.href = `./open5gs/${nf.name.toLowerCase()}/index.html`;
  });
  nfGrid.appendChild(btn);
});

// Build Core NF flow
function buildCoreGrid() {
  const container = document.getElementById("core-nf-flow");
  container.innerHTML = "";

  open5gsNFs.forEach((nf, idx) => {
    const state = coreNFState[nf.name];

    const item = document.createElement("div");
    item.className = "core-flow-item";
    item.id = `core-flow-item-${nf.name}`;

    const btn = document.createElement("button");
    btn.className =
      "core-nf-btn" +
      (state.visited ? " visited" : "") +
      (state.skipped ? " skipped" : "");
    btn.id = `core-nf-btn-${nf.name}`;
    btn.innerHTML = `
      <span class="core-nf-name">${nf.name}</span>
      <span class="core-nf-sub">${nf.full}</span>
      ${state.visited ? '<span class="core-nf-badge visited-badge">✓ Configured</span>' : ""}
      ${state.skipped ? '<span class="core-nf-badge skipped-badge">Skipped</span>' : ""}
    `;
    btn.addEventListener("click", () => openCoreNF(nf.name));

    item.appendChild(btn);

    if (idx < open5gsNFs.length - 1) {
      const arrow = document.createElement("div");
      arrow.className = "core-flow-arrow";
      arrow.innerHTML = "→";
      item.appendChild(arrow);
    }

    container.appendChild(item);
  });
}

// ── Form helpers (mirrored from options-form.nix generated script) ────────────

const isLeaf = (node) =>
  node && ["type", "description", "default", "example"].every((k) => k in node);
const isListOfSub = (node) => node && node.__listOfSubmodule === true;

// Per-NF list registries (keyed by nfName + pathStr)
const coreListRegistries = {};

function getCoreListRegistry(nfName) {
  if (!coreListRegistries[nfName]) coreListRegistries[nfName] = {};
  return coreListRegistries[nfName];
}

function renderCoreFields(nfName, node, path, form) {
  const frag = document.createDocumentFragment();
  Object.entries(node).forEach(([key, val]) => {
    const full = [...path, key];
    if (isLeaf(val)) {
      frag.appendChild(renderCoreInput(full, val));
    } else if (isListOfSub(val)) {
      frag.appendChild(renderCoreListOfSub(nfName, full, val, form));
    } else {
      const fs = document.createElement("fieldset");
      const legend = document.createElement("legend");
      legend.textContent = full.join(".");
      fs.appendChild(legend);
      fs.appendChild(renderCoreFields(nfName, val, full, form));
      frag.appendChild(fs);
    }
  });
  return frag;
}

function renderCoreListOfSub(nfName, path, spec, form) {
  const pathStr = path.join(".");
  const registry = getCoreListRegistry(nfName);

  const fs = document.createElement("fieldset");
  const legend = document.createElement("legend");
  legend.textContent = pathStr + " (list)";
  fs.appendChild(legend);

  if (spec.description) {
    const desc = document.createElement("div");
    desc.style.cssText =
      "font-size:0.8rem;color:var(--text-muted);margin-bottom:0.6rem;";
    desc.textContent = spec.description;
    fs.appendChild(desc);
  }

  const itemsContainer = document.createElement("div");
  itemsContainer.dataset.listPath = pathStr;
  fs.appendChild(itemsContainer);

  registry[pathStr] = {
    container: itemsContainer,
    subOptions: spec.subOptions,
    path,
  };

  const defaults = Array.isArray(spec.default) ? spec.default : [];
  defaults.forEach((defaultVal) =>
    addCoreListItem(nfName, pathStr, defaultVal, form),
  );

  const addBtn = document.createElement("button");
  addBtn.type = "button";
  addBtn.className = "add-item";
  addBtn.textContent = "+ Add item";
  addBtn.addEventListener("click", () =>
    addCoreListItem(nfName, pathStr, {}, form),
  );
  fs.appendChild(addBtn);

  return fs;
}

function addCoreListItem(nfName, pathStr, defaultVal, form) {
  const registry = getCoreListRegistry(nfName);
  const reg = registry[pathStr];
  const idx = reg.container.children.length;
  const itemDiv = document.createElement("div");
  itemDiv.className = "list-item";
  itemDiv.dataset.listIndex = idx;

  const idxLabel = document.createElement("div");
  idxLabel.className = "list-item-index";
  idxLabel.textContent = "Item " + (idx + 1);
  itemDiv.appendChild(idxLabel);

  const removeBtn = document.createElement("button");
  removeBtn.type = "button";
  removeBtn.className = "remove";
  removeBtn.textContent = "✕";
  removeBtn.addEventListener("click", () => itemDiv.remove());
  itemDiv.appendChild(removeBtn);

  Object.entries(reg.subOptions).forEach(([key, subSpec]) => {
    const itemPath = [...reg.path, "__item__" + idx, key];
    if (isLeaf(subSpec)) {
      const merged = Object.assign({}, subSpec, {
        default:
          defaultVal && defaultVal[key] !== undefined
            ? defaultVal[key]
            : subSpec.default,
      });
      itemDiv.appendChild(renderCoreInput(itemPath, merged));
    }
  });

  reg.container.appendChild(itemDiv);
}

function renderCoreInput(path, spec) {
  const name = path.join(".");
  const wrap = document.createElement("label");
  const head = document.createElement("strong");
  head.textContent = name;
  const desc = document.createElement("div");
  desc.textContent = spec.description || "";
  let input;
  const typ = (spec.type || "").toLowerCase();
  if (typ.includes("bool")) {
    input = document.createElement("input");
    input.type = "checkbox";
    if (spec.default === true) input.checked = true;
  } else if (typ.includes("int") || ["port", "number"].includes(typ)) {
    input = document.createElement("input");
    input.type = "number";
    if (spec.default !== null && spec.default !== undefined)
      input.value = spec.default;
  } else {
    input = document.createElement("input");
    input.type = "text";
    if (spec.default !== null && spec.default !== undefined)
      input.value = spec.default;
  }
  input.name = name;
  if (spec.example) input.placeholder = String(spec.example);
  wrap.appendChild(head);
  wrap.appendChild(desc);
  wrap.appendChild(input);
  return wrap;
}

function coerceCore(spec, raw) {
  if (raw === null || raw === "") return spec.default;
  const typ = (spec.type || "").toLowerCase();
  if (typ.includes("bool")) return raw === "on";
  if (typ.includes("int") || ["port", "number"].includes(typ)) {
    const n = parseInt(raw, 10);
    return Number.isNaN(n) ? spec.default : n;
  }
  return raw;
}

function collectCoreList(nfName, pathStr, form) {
  const registry = getCoreListRegistry(nfName);
  const reg = registry[pathStr];
  const items = [];
  Array.from(reg.container.children).forEach((itemDiv) => {
    const obj = {};
    Object.entries(reg.subOptions).forEach(([key, subSpec]) => {
      const name = [
        ...reg.path,
        "__item__" + itemDiv.dataset.listIndex,
        key,
      ].join(".");
      const field = form.elements.namedItem(name);
      const raw = field
        ? field.type === "checkbox"
          ? field.checked
            ? "on"
            : ""
          : field.value
        : "";
      obj[key] = coerceCore(subSpec, raw);
    });
    items.push(obj);
  });
  return items;
}

function collectCoreForm(nfName, node, path, form) {
  const result = {};
  Object.entries(node).forEach(([key, val]) => {
    const full = [...path, key];
    if (isLeaf(val)) {
      const name = full.join(".");
      const field = form.elements.namedItem(name);
      const raw = field
        ? field.type === "checkbox"
          ? field.checked
            ? "on"
            : ""
          : field.value
        : "";
      result[key] = coerceCore(val, raw);
    } else if (isListOfSub(val)) {
      result[key] = collectCoreList(nfName, full.join("."), form);
    } else {
      result[key] = collectCoreForm(nfName, val, full, form);
    }
  });
  return result;
}

// ── Open individual NF config within Build Core ───────────────────────────────

function openCoreNF(nfName) {
  const nf = open5gsNFs.find((n) => n.name === nfName);
  if (!nf) return;

  const state = coreNFState[nfName];
  state.visited = true;

  // Update the button state in the flow
  buildCoreGrid();

  // Populate NF config panel
  document.getElementById("core-nf-config-title").textContent =
    `${nf.name} — ${nf.full}`;
  document.getElementById("core-nf-config-name").textContent = nf.name;

  // Render form from NF_SPECS if available
  const form = document.getElementById("core-nf-form");
  form.innerHTML = "";
  // Reset per-NF list registry so re-opening rebuilds cleanly
  if (coreListRegistries[nfName]) delete coreListRegistries[nfName];

  const nfKey = nfName.toUpperCase();
  const nfSpec = window.NF_SPECS && window.NF_SPECS[nfKey];
  if (nfSpec && nfSpec.spec) {
    form.appendChild(renderCoreFields(nfName, nfSpec.spec, [], form));
  } else {
    const msg = document.createElement("p");
    msg.style.cssText = "color:var(--text-muted);font-size:0.88rem;";
    msg.textContent = "No configurable options found for this NF.";
    form.appendChild(msg);
  }

  const skipBtn = document.getElementById("core-nf-skip-btn");
  const undoSkipBtn = document.getElementById("core-nf-undo-skip-btn");

  if (state.skipped) {
    skipBtn.style.display = "none";
    undoSkipBtn.style.display = "inline-flex";
  } else {
    skipBtn.style.display = "inline-flex";
    undoSkipBtn.style.display = "none";
  }

  skipBtn.onclick = () => skipCoreNF(nfName);
  undoSkipBtn.onclick = () => undoSkipCoreNF(nfName);

  // Find prev/next
  const idx = open5gsNFs.findIndex((n) => n.name === nfName);
  const prevBtn = document.getElementById("core-nf-prev-btn");
  const nextBtn = document.getElementById("core-nf-next-btn");

  if (idx > 0) {
    prevBtn.style.display = "inline-flex";
    prevBtn.onclick = () => {
      saveCurrentNFValues(nfName);
      openCoreNF(open5gsNFs[idx - 1].name);
    };
  } else {
    prevBtn.style.display = "none";
  }

  if (idx < open5gsNFs.length - 1) {
    nextBtn.textContent = "Next →";
    nextBtn.style.display = "inline-flex";
    nextBtn.onclick = () => {
      saveCurrentNFValues(nfName);
      openCoreNF(open5gsNFs[idx + 1].name);
    };
  } else {
    nextBtn.textContent = "✓ Done";
    nextBtn.style.display = "inline-flex";
    nextBtn.onclick = () => {
      saveCurrentNFValues(nfName);
      showPanel("panel-build-core", ["Home", "Open5GS", "Build Core"]);
    };
  }

  showPanel("panel-core-nf-config", ["Home", "Open5GS", "Build Core", nf.name]);
}

function saveCurrentNFValues(nfName) {
  const nfKey = nfName.toUpperCase();
  const nfSpec = window.NF_SPECS && window.NF_SPECS[nfKey];
  const form = document.getElementById("core-nf-form");
  if (nfSpec && nfSpec.spec) {
    coreNFValues[nfName] = collectCoreForm(nfName, nfSpec.spec, [], form);
  }
}

function skipCoreNF(nfName) {
  coreNFState[nfName].skipped = true;
  buildCoreGrid();

  const skipBtn = document.getElementById("core-nf-skip-btn");
  const undoSkipBtn = document.getElementById("core-nf-undo-skip-btn");
  skipBtn.style.display = "none";
  undoSkipBtn.style.display = "inline-flex";
}

function undoSkipCoreNF(nfName) {
  coreNFState[nfName].skipped = false;
  buildCoreGrid();

  const skipBtn = document.getElementById("core-nf-skip-btn");
  const undoSkipBtn = document.getElementById("core-nf-undo-skip-btn");
  skipBtn.style.display = "inline-flex";
  undoSkipBtn.style.display = "none";
}

function resetBuildCore() {
  document.getElementById("reset-warning").classList.add("show");
}

function cancelResetBuildCore() {
  document.getElementById("reset-warning").classList.remove("show");
}

function confirmResetBuildCore() {
  open5gsNFs.forEach((nf) => {
    coreNFState[nf.name].visited = false;
    coreNFState[nf.name].skipped = false;
    delete coreNFValues[nf.name];
  });
  document.getElementById("reset-warning").classList.remove("show");
  document.getElementById("core-output").value = "";
  buildCoreGrid();
}

// ── Nix generation ────────────────────────────────────────────────────────────

function toNix(val, depth) {
  depth = depth || 0;
  const pad = "  ".repeat(depth);
  if (val === null || val === undefined) return "null";
  if (val === true) return "true";
  if (val === false) return "false";
  if (Array.isArray(val)) {
    if (val.length === 0) return "[ ]";
    const items = val.map((v) => pad + "  " + toNix(v, depth + 1)).join("\n");
    return "[\n" + items + "\n" + pad + "]";
  }
  if (typeof val === "object") {
    const lines = Object.entries(val).map(
      ([k, v]) => pad + "  " + k + " = " + toNix(v, depth + 1) + ";",
    );
    return "{\n" + lines.join("\n") + "\n" + pad + "}";
  }
  if (typeof val === "number") return String(val);
  return '"' + String(val).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
}

function generateCoreFlake() {
  const configParts = [];

  open5gsNFs.forEach((nf) => {
    if (coreNFState[nf.name].skipped) return;

    const nfKey = nf.name.toUpperCase();
    const nfSpec = window.NF_SPECS && window.NF_SPECS[nfKey];
    if (!nfSpec) return;

    const rootAttr = nfSpec.rootAttr;
    const values = coreNFValues[nf.name] || null;
    if (values) {
      configParts.push("        " + rootAttr + " = " + toNix(values, 2) + ";");
    }
  });

  return `{
  description = "NixCore Open5GS flake";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixcore = {
      url = "git+https://gitlab.flux.utah.edu/nixcore/nixcore.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixcore,
    ...
  }: let
    config = {
${configParts.join("\n")}
    };

    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];

    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    packages = forAllSystems (system: let
      ogs = nixcore.packages.\${system}.mkOgsPkg config;
    in {
      inherit ogs;
      default = ogs;
    });
  };
}`;
}

// ── Build Core generate / copy / download wiring ─────────────────────────────

document.getElementById("core-generate-btn").addEventListener("click", () => {
  document.getElementById("core-output").value = generateCoreFlake();
});

document.getElementById("core-copy-btn").addEventListener("click", () => {
  const out = document.getElementById("core-output");
  if (!out.value) return;
  navigator.clipboard.writeText(out.value).then(() => {
    const msg = document.getElementById("core-copy-msg");
    msg.classList.add("show");
    setTimeout(() => msg.classList.remove("show"), 1800);
  });
});

document.getElementById("core-download-btn").addEventListener("click", () => {
  const out = document.getElementById("core-output");
  if (!out.value) return;
  const blob = new Blob([out.value], { type: "text/plain" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = "flake.nix";
  a.click();
  URL.revokeObjectURL(url);
});

// ── Panel navigation ──────────────────────────────────────────────────────────

function showPanel(id, crumbs) {
  document
    .querySelectorAll(".panel")
    .forEach((p) => p.classList.remove("active"));
  document.getElementById(id).classList.add("active");
  updateBreadcrumb(crumbs);
  hideSoon();

  if (id === "panel-build-core") {
    buildCoreGrid();
  }
}

function goBack(panelId, crumbs) {
  showPanel(panelId, crumbs);
}

function selectStack(stack) {
  if (stack === "open5gs") {
    showPanel("panel-open5gs", ["Home", "Open5GS"]);
  }
}

function comingSoon(name) {
  hideSoon();
  document.getElementById("coming-soon-name").textContent = name;
  document.getElementById("coming-soon-msg").classList.add("show");
}

function hideSoon() {
  document.getElementById("coming-soon-msg").classList.remove("show");
}

function updateBreadcrumb(crumbs) {
  const bc = document.getElementById("breadcrumb");
  bc.innerHTML = crumbs
    .map((c, i) => {
      if (i < crumbs.length - 1) {
        return (
          '<a onclick="breadcrumbNav(' +
          i +
          ')">' +
          c +
          '</a><span class="sep"> / </span>'
        );
      }
      return "<span>" + c + "</span>";
    })
    .join("");
}

// Breadcrumb back navigation
const panelMap = [
  { panel: "panel-home", crumbs: ["Home"] },
  { panel: "panel-open5gs", crumbs: ["Home", "Open5GS"] },
  { panel: "panel-single-nf", crumbs: ["Home", "Open5GS", "Single NF"] },
  { panel: "panel-build-core", crumbs: ["Home", "Open5GS", "Build Core"] },
];

function breadcrumbNav(idx) {
  const entry = panelMap[idx];
  if (entry) showPanel(entry.panel, entry.crumbs);
}
