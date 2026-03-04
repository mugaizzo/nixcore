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

// Panel navigation
function showPanel(id, crumbs) {
  document
    .querySelectorAll(".panel")
    .forEach((p) => p.classList.remove("active"));
  document.getElementById(id).classList.add("active");
  updateBreadcrumb(crumbs);
  hideSoon();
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
];

function breadcrumbNav(idx) {
  const entry = panelMap[idx];
  if (entry) showPanel(entry.panel, entry.crumbs);
}
