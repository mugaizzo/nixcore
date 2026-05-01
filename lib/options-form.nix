{
  pkgs ? import <nixpkgs> {},
  lib ? pkgs.lib,
}: let
  # ── Layer 1: pure data extraction ─────────────────────────────────────────
  mkFormSpec = {
    modulePath,
    optionPath,
    extraArgs ? {},
    title ? "Options form",
  }: let
    evaled = lib.evalModules {
      modules = [
        {
          _module.args =
            {
              inherit lib pkgs;
            }
            // extraArgs;
        }
        modulePath
      ];
    };

    isOption = x: (x ? _type) && (x._type == "option");

    # Try to get sub-options from a listOf/nullOr submodule type
    getSubOptions = opt:
      if opt ? type
      then let
        getElemType = t:
          if t ? nestedTypes && t.nestedTypes ? elemType
          then t.nestedTypes.elemType
          else null;

        elemType = getElemType opt.type;
      in
        if elemType == null
        then null
        else if elemType ? getSubOptions
        then let
          sub = elemType.getSubOptions [];
        in
          if sub != {}
          then sub
          else null
        else let
          inner = getElemType elemType;
        in
          if inner == null
          then null
          else if inner ? getSubOptions
          then let
            sub = inner.getSubOptions [];
          in
            if sub != {}
            then sub
            else null
          else null
      else null;

    # Propagate a parent default attrset into a sanitized node tree so that
    # leaf fields carry the right leaf option defaults.
    applyDefaults = node: parentDefault:
      if parentDefault == null || !(builtins.isAttrs parentDefault)
      then node
      else
        lib.mapAttrs (
          key: child: let
            childDefault =
              if parentDefault ? ${key}
              then parentDefault.${key}
              else null;
          in
            if child ? __listOfSubmodule
            then child # list defaults are already embedded
            else if child ? type # leaf option — patch default
            then
              child
              // {
                default =
                  if childDefault != null
                  then childDefault
                  else child.default;
              }
            else applyDefaults child childDefault # nested attrset — recurse
        )
        node;

    sanitize = opt:
      if opt ? type && opt.type ? name
      then let
        sub = getSubOptions opt;
        filteredSub =
          if sub != null
          then lib.filterAttrs (name: _: name != "_module" && name != "generated") sub
          else null;

        # Detect a bare submodule: the type itself exposes getSubOptions (not via elemType)
        bareSubRaw =
          if filteredSub == null && opt.type ? getSubOptions
          then let
            s = opt.type.getSubOptions [];
          in
            if s != {}
            then lib.filterAttrs (name: _: name != "_module" && name != "generated") s
            else null
          else null;
      in
        if filteredSub != null
        then {
          __listOfSubmodule = true;
          description = opt.description or "";
          default = opt.default or [];
          subOptions = lib.mapAttrs (_: subOpt: sanitize subOpt) filteredSub;
        }
        else if bareSubRaw != null
        then
          # Expand bare submodule as a nested attrset of sanitized children,
          # then patch each leaf's default from the parent's default attrset.
          let
            expanded = lib.mapAttrs (_: subOpt: sanitize subOpt) bareSubRaw;
            parentDefault = opt.default or null;
          in
            applyDefaults expanded parentDefault
        else {
          type = opt.type.name;
          description = opt.description or "";
          default = opt.default or null;
          example = opt.example or null;
        }
      else {
        type = "any";
        description = opt.description or "";
        default = opt.default or null;
        example = opt.example or null;
      };

    rawOptions = lib.getAttrFromPath optionPath evaled.options;

    tree =
      lib.mapAttrsRecursiveCond
      (as: !(isOption as))
      (path: opt: sanitize opt)
      (lib.filterAttrsRecursive (name: _: name != "_module" && name != "generated") rawOptions);
  in {
    inherit title;
    rootAttr = builtins.concatStringsSep "." optionPath;
    jsonSpec = builtins.toJSON tree;
  };

  # ── Layer 2: webpage builder ───────────────────────────────────────────────
  mkWebPage = {
    formSpec,
    description ? "Open5GS YAML generator",
  }: let
    inherit (formSpec) title rootAttr jsonSpec;

    css =
      # css
      ''
        :root[data-theme="light"] {
          --bg: #f5f5f5;
          --surface: #ffffff;
          --border: #d0d0d0;
          --border-dashed: #b0b0b0;
          --text: #222222;
          --text-muted: #555555;
          --accent: #c0392b;
          --accent-hover: #a93226;
          --input-bg: #ffffff;
                --input-border: #cccccc;
                --btn-bg: #c0392b;
                --btn-text: #ffffff;
                --badge-bg: #eee;
                --badge-text: #444;
                --legend: #c0392b;
                --shadow: 0 2px 8px rgba(0,0,0,0.08);
              }
              :root[data-theme="rust"] {
                --bg: #1a1a18;
                --surface: #242320;
                --border: #4a3f35;
                --border-dashed: #5a4a3a;
                --text: #e8dfd0;
                --text-muted: #a89880;
                --accent: #d4631a;
                --accent-hover: #e07730;
                --input-bg: #1e1c1a;
                --input-border: #5a4a3a;
                --btn-bg: #d4631a;
                --btn-text: #fff;
                --badge-bg: #352e28;
                --badge-text: #d4a57a;
                --legend: #d4631a;
                --shadow: 0 2px 12px rgba(0,0,0,0.4);
              }
              :root[data-theme="coal"] {
                --bg: #111111;
                --surface: #1c1c1c;
                --border: #333333;
                --border-dashed: #444444;
                --text: #e0e0e0;
                --text-muted: #888888;
                --accent: #e0e0e0;
                --accent-hover: #ffffff;
                --input-bg: #181818;
                --input-border: #3a3a3a;
                --btn-bg: #333333;
                --btn-text: #e0e0e0;
                --badge-bg: #252525;
                --badge-text: #aaaaaa;
                --legend: #aaaaaa;
                --shadow: 0 2px 12px rgba(0,0,0,0.6);
              }
              :root[data-theme="navy"] {
                --bg: #0d1b2a;
                --surface: #112233;
                --border: #1e3a5f;
                --border-dashed: #2a4a70;
                --text: #c8d8e8;
                --text-muted: #7090b0;
                --accent: #3a8fc7;
                --accent-hover: #5aaee0;
                --input-bg: #0a1828;
                --input-border: #1e3a5f;
                --btn-bg: #1a5a9a;
                --btn-text: #e0f0ff;
                --badge-bg: #0f2a44;
                --badge-text: #5aaee0;
                --legend: #5aaee0;
                --shadow: 0 2px 16px rgba(0,0,0,0.5);
              }
              :root[data-theme="ayu"] {
                --bg: #0f1923;
                --surface: #14202c;
                --border: #253545;
                --border-dashed: #2e4458;
                --text: #cccac2;
                --text-muted: #6b7d8f;
                --accent: #ffb454;
                --accent-hover: #ffc970;
                --input-bg: #0d1820;
                --input-border: #253545;
                --btn-bg: #e6b450;
                --btn-text: #0f1923;
                --badge-bg: #182030;
                --badge-text: #ffb454;
                --legend: #ffb454;
                --shadow: 0 2px 14px rgba(0,0,0,0.5);
              }

              *, *::before, *::after { box-sizing: border-box; }

              body {
                font-family: 'Segoe UI', system-ui, sans-serif;
                background: var(--bg);
                color: var(--text);
                max-width: 900px;
                margin: 0 auto;
                padding: 2rem 1.5rem 4rem;
                transition: background 0.2s, color 0.2s;
              }

              /* Top bar */
              .topbar {
                display: flex;
                align-items: center;
                justify-content: space-between;
                margin-bottom: 2rem;
                flex-wrap: wrap;
                gap: 0.75rem;
              }
              h1 {
                margin: 0;
                font-size: 1.6rem;
                letter-spacing: 0.01em;
                color: var(--text);
              }

              /* Theme switcher */
              .theme-switcher {
                display: flex;
                align-items: center;
                gap: 0.4rem;
                background: var(--surface);
                border: 1px solid var(--border);
                border-radius: 999px;
                padding: 0.25rem 0.5rem;
                box-shadow: var(--shadow);
              }
              .theme-switcher span {
                font-size: 0.72rem;
                color: var(--text-muted);
                padding-right: 0.3rem;
                white-space: nowrap;
              }
              .theme-btn {
                border: 2px solid transparent;
                border-radius: 50%;
                width: 22px;
                height: 22px;
                cursor: pointer;
                transition: transform 0.15s, border-color 0.15s;
                padding: 0;
                outline: none;
              }
              .theme-btn:hover { transform: scale(1.2); }
              .theme-btn.active { border-color: var(--accent); transform: scale(1.15); }
              .theme-btn[data-t="light"]  { background: #f5f5f5; }
              .theme-btn[data-t="rust"]   { background: linear-gradient(135deg,#1a1a18 50%,#d4631a 50%); }
              .theme-btn[data-t="coal"]   { background: #1c1c1c; }
              .theme-btn[data-t="navy"]   { background: linear-gradient(135deg,#0d1b2a 50%,#3a8fc7 50%); }
              .theme-btn[data-t="ayu"]    { background: linear-gradient(135deg,#0f1923 50%,#ffb454 50%); }

              /* Fieldset */
              fieldset {
                border: 1px solid var(--border);
                border-radius: 8px;
                padding: 1.2rem 1.4rem;
                margin-bottom: 1.2rem;
                background: var(--surface);
                box-shadow: var(--shadow);
              }
              legend {
                font-weight: 600;
                font-size: 0.85rem;
                color: var(--legend);
                letter-spacing: 0.04em;
                text-transform: uppercase;
                padding: 0 0.5rem;
              }

              /* Labels & inputs */
              label {
                display: block;
                margin-bottom: 0.9rem;
              }
              label strong {
                display: block;
                font-size: 0.82rem;
                color: var(--accent);
                margin-bottom: 0.15rem;
                letter-spacing: 0.02em;
              }
              label div {
                font-size: 0.75rem;
                color: var(--text-muted);
                margin-bottom: 0.25rem;
              }
              input[type=text],
              input[type=number] {
                width: 100%;
                padding: 0.45rem 0.65rem;
                background: var(--input-bg);
                border: 1px solid var(--input-border);
                border-radius: 5px;
                color: var(--text);
                font-size: 0.9rem;
                transition: border-color 0.15s, box-shadow 0.15s;
                outline: none;
              }
              input[type=text]:focus,
              input[type=number]:focus {
                border-color: var(--accent);
                box-shadow: 0 0 0 2px color-mix(in srgb, var(--accent) 25%, transparent);
              }
              input[type=checkbox] {
                width: 1rem;
                height: 1rem;
                accent-color: var(--accent);
                cursor: pointer;
              }

              /* List items */
              .list-item {
                border: 1px dashed var(--border-dashed);
                border-radius: 6px;
                padding: 0.9rem 0.9rem 0.5rem;
                margin-bottom: 0.75rem;
                position: relative;
                background: var(--bg);
              }
              .list-item-index {
                font-size: 0.7rem;
                color: var(--text-muted);
                margin-bottom: 0.5rem;
                font-style: italic;
              }
              button.remove {
                position: absolute;
                top: 0.5rem;
                right: 0.5rem;
                background: transparent;
                border: 1px solid var(--border-dashed);
                border-radius: 4px;
                color: var(--text-muted);
                cursor: pointer;
                font-size: 0.75rem;
                padding: 0.1rem 0.4rem;
                transition: background 0.15s, color 0.15s;
              }
              button.remove:hover {
                background: #c0392b22;
                color: #e05050;
                border-color: #e05050;
              }

              /* Buttons */
              .btn-row {
                display: flex;
                gap: 0.75rem;
                margin-top: 1.5rem;
                flex-wrap: wrap;
                align-items: center;
              }
              button.add-item,
              button#submit {
                background: var(--btn-bg);
                color: var(--btn-text);
                border: none;
                border-radius: 6px;
                padding: 0.5rem 1.1rem;
                font-size: 0.88rem;
                font-weight: 600;
                cursor: pointer;
                letter-spacing: 0.02em;
                transition: opacity 0.15s, transform 0.1s;
              }
              button.add-item:hover,
              button#submit:hover { opacity: 0.85; transform: translateY(-1px); }
              button.add-item:active,
              button#submit:active { transform: translateY(0); }

              button#copy {
                background: transparent;
                border: 1px solid var(--border);
                color: var(--text-muted);
                border-radius: 6px;
                padding: 0.5rem 1rem;
                font-size: 0.88rem;
                cursor: pointer;
                transition: border-color 0.15s, color 0.15s;
              }
              button#copy:hover { border-color: var(--accent); color: var(--accent); }

              button#download {
                background: transparent;
                border: 1px solid var(--border);
                color: var(--text-muted);
                border-radius: 6px;
                padding: 0.5rem 1rem;
                font-size: 0.88rem;
                cursor: pointer;
                transition: border-color 0.15s, color 0.15s;
              }
              button#download:hover { border-color: var(--accent); color: var(--accent); }

            .form-wrapper {
              position: relative;
              display: flex;
              align-items: flex-start;
              gap: 1rem;
            }
            #form {
              flex: 1;
              min-width: 0;
            }
            #fab {
              position: sticky;
              top: 50vh;
              align-self: flex-start;
              background: var(--btn-bg);
              color: var(--btn-text);
              border: none;
              border-radius: 999px;
              padding: 0.65rem 1.3rem;
              font-size: 0.9rem;
              font-weight: 600;
              cursor: pointer;
              box-shadow: 0 4px 16px rgba(0,0,0,0.3);
              letter-spacing: 0.02em;
              transition: opacity 0.15s, transform 0.1s;
              white-space: nowrap;
            }
            #fab:hover { opacity: 0.85; transform: translateY(-2px); }
            #fab:active { transform: translateY(0); }

              /* Output section */
              .output-section { margin-top: 2rem; }
              .output-section h2 {
                font-size: 1rem;
                color: var(--text-muted);
                text-transform: uppercase;
                letter-spacing: 0.06em;
                margin-bottom: 0.5rem;
              }
              textarea {
                width: 100%;
                height: 240px;
                background: var(--input-bg);
                border: 1px solid var(--input-border);
                border-radius: 6px;
                color: var(--text);
                font-family: 'JetBrains Mono', 'Fira Code', 'Cascadia Code', monospace;
                font-size: 0.82rem;
                padding: 0.75rem;
                resize: vertical;
                outline: none;
                transition: border-color 0.15s;
              }
        textarea:focus { border-color: var(--accent); }

        .copy-msg {
          font-size: 0.78rem;
          color: var(--accent);
          margin-left: 0.5rem;
          opacity: 0;
          transition: opacity 0.3s;
        }
        .copy-msg.show { opacity: 1; }
      '';

    js =
      # JavaScript
      ''
        const spec = ${jsonSpec};
        const form = document.getElementById("form");
        const output = document.getElementById("output");

        // Theme switcher
        const root = document.documentElement;
        document.querySelectorAll(".theme-btn").forEach(btn => {
          btn.addEventListener("click", () => {
            root.dataset.theme = btn.dataset.t;
            document.querySelectorAll(".theme-btn").forEach(b => b.classList.remove("active"));
                  btn.classList.add("active");
                  try { localStorage.setItem("nix-form-theme", btn.dataset.t); } catch(_) {}
                });
              });
              try {
                const saved = localStorage.getItem("nix-form-theme");
                if (saved) {
                  root.dataset.theme = saved;
                  document.querySelectorAll(".theme-btn").forEach(b => {
                    b.classList.toggle("active", b.dataset.t === saved);
                  });
                }
              } catch(_) {}

              // Sync theme changes from other tabs/pages
              window.addEventListener("storage", (e) => {
                if (e.key !== "nix-form-theme" || !e.newValue) return;
                root.dataset.theme = e.newValue;
                document.querySelectorAll(".theme-btn").forEach(b => {
                  b.classList.toggle("active", b.dataset.t === e.newValue);
                });
              });

              // Copy button
              document.getElementById("copy").addEventListener("click", () => {
                if (!output.value) return;
                navigator.clipboard.writeText(output.value).then(() => {
                  const msg = document.getElementById("copy-msg");
                  msg.classList.add("show");
                  setTimeout(() => msg.classList.remove("show"), 1800);
                });
              });

              // Download button
              document.getElementById("download").addEventListener("click", () => {
                if (!output.value) return;
                const blob = new Blob([output.value], { type: "text/plain" });
                const url = URL.createObjectURL(blob);
                const a = document.createElement("a");
                a.href = url;
                a.download = "flake.nix";
                a.click();
                URL.revokeObjectURL(url);
              });

              const isLeaf = (node) => node && ["type","description","default","example"].every(k => k in node);
              const isListOfSub = (node) => node && node.__listOfSubmodule === true;

              const listRegistry = {};

              function renderFields(node, path = []) {
                const frag = document.createDocumentFragment();
                Object.entries(node).forEach(([key, val]) => {
                  const full = [...path, key];
                  if (isLeaf(val)) {
                    frag.appendChild(renderInput(full, val));
                  } else if (isListOfSub(val)) {
                    frag.appendChild(renderListOfSub(full, val));
                  } else {
                    const fs = document.createElement("fieldset");
                    const legend = document.createElement("legend");
                    legend.textContent = full.join(".");
                    fs.appendChild(legend);
                    fs.appendChild(renderFields(val, full));
                    frag.appendChild(fs);
                  }
                });
                return frag;
              }

              function renderListOfSub(path, spec) {
                const pathStr = path.join(".");
                const fs = document.createElement("fieldset");
                const legend = document.createElement("legend");
                legend.textContent = pathStr + " (list)";
                fs.appendChild(legend);
                if (spec.description) {
                  const desc = document.createElement("div");
                  desc.style.cssText = "font-size:0.8rem;color:var(--text-muted);margin-bottom:0.6rem;";
                  desc.textContent = spec.description;
                  fs.appendChild(desc);
                }

                const itemsContainer = document.createElement("div");
                itemsContainer.dataset.listPath = pathStr;
                fs.appendChild(itemsContainer);

                listRegistry[pathStr] = { container: itemsContainer, subOptions: spec.subOptions, path };

                const defaults = Array.isArray(spec.default) ? spec.default : [];
                defaults.forEach(defaultVal => addListItem(pathStr, defaultVal));

                const addBtn = document.createElement("button");
                addBtn.type = "button";
                addBtn.className = "add-item";
                addBtn.textContent = "+ Add item";
                addBtn.addEventListener("click", () => addListItem(pathStr, {}));
                fs.appendChild(addBtn);

                return fs;
              }

              function addListItem(pathStr, defaultVal) {
                const reg = listRegistry[pathStr];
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
                      default: (defaultVal && defaultVal[key] !== undefined) ? defaultVal[key] : subSpec.default
                    });
                    itemDiv.appendChild(renderInput(itemPath, merged));
                  }
                });

                reg.container.appendChild(itemDiv);
              }

              function renderInput(path, spec) {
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
                } else if (typ.includes("int") || ["port","number"].includes(typ)) {
                  input = document.createElement("input");
                  input.type = "number";
                  if (spec.default !== null && spec.default !== undefined) input.value = spec.default;
                } else {
                  input = document.createElement("input");
                  input.type = "text";
                  if (spec.default !== null && spec.default !== undefined) input.value = spec.default;
                }
                input.name = name;
                if (spec.example) input.placeholder = String(spec.example);
                wrap.appendChild(head);
                wrap.appendChild(desc);
                wrap.appendChild(input);
                return wrap;
              }

              form.appendChild(renderFields(spec));

              function coerce(spec, raw) {
                if (raw === null || raw === "") return spec.default;
                const typ = (spec.type || "").toLowerCase();
                if (typ.includes("bool")) return raw === "on";
                if (typ.includes("int") || ["port","number"].includes(typ)) {
                  const n = parseInt(raw, 10);
                  return Number.isNaN(n) ? spec.default : n;
                }
                return raw;
              }

              function collectList(pathStr) {
                const reg = listRegistry[pathStr];
                const items = [];
                Array.from(reg.container.children).forEach((itemDiv) => {
                  const obj = {};
                  Object.entries(reg.subOptions).forEach(([key, subSpec]) => {
                    const name = [...reg.path, "__item__" + itemDiv.dataset.listIndex, key].join(".");
                    const field = form.elements.namedItem(name);
                    const raw = field
                      ? (field.type === "checkbox" ? (field.checked ? "on" : "") : field.value)
                      : "";
                    obj[key] = coerce(subSpec, raw);
                  });
                  items.push(obj);
                });
                return items;
              }

              function collect(node, path = []) {
                const result = {};
                Object.entries(node).forEach(([key, val]) => {
                  const full = [...path, key];
                  if (isLeaf(val)) {
                    const name = full.join(".");
                    const field = form.elements.namedItem(name);
                    const raw = field
                      ? (field.type === "checkbox" ? (field.checked ? "on" : "") : field.value)
                      : "";
                    result[key] = coerce(val, raw);
                  } else if (isListOfSub(val)) {
                    result[key] = collectList(full.join("."));
                  } else {
                    result[key] = collect(val, full);
                  }
                });
                return result;
              }

              function toNix(val, depth = 0) {
                const pad = "  ".repeat(depth);
                if (val === null) return "null";
                if (val === true) return "true";
                if (val === false) return "false";
                if (Array.isArray(val)) {
                  if (val.length === 0) return "[ ]";
                  const items = val.map(v => pad + "  " + toNix(v, depth + 1)).join("\n");
                  return "[\n" + items + "\n" + pad + "]";
                }
                if (typeof val === "object") {
                  const lines = Object.entries(val)
                    .map(([k,v]) => pad + "  " + k + " = " + toNix(v, depth + 1) + ";");
                  return "{\n" + lines.join("\n") + "\n" + pad + "}";
          }
          if (typeof val === "number") return String(val);
          return '"' + String(val).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
        }

        function generateFlake(values) {
          return `
            {
              description = "${description}";
              inputs = {
                nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
                nixcore = {
                  url = "https://anonymous.4open.science/r/nixcore-6A4F/";
                  inputs.nixpkgs.follows = "nixpkgs";
                };
              };

              outputs = {
                nixpkgs,
                nixcore,
                ...
              }: let
                config = {
                     `
            + "${rootAttr} = " + toNix(values, 1) + ";\n"
            + `   };

                systems = [
                  "x86_64-linux"
                  "aarch64-linux"
                  "x86_64-darwin"
                  "aarch64-darwin"
                ];

                forAllSystems = nixpkgs.lib.genAttrs systems;
              in {
                packages = forAllSystems (system: let
                  ogs = nixcore.packages.$\{system\}.mkOgsPkg config;
                in {
                  inherit ogs;
                  default = ogs;
                });
              };
            }`;
        }

        document.getElementById("submit").addEventListener("click", (e) => {
          e.preventDefault();
          output.value = generateFlake(collect(spec));
        });

        document.getElementById("fab").addEventListener("click", (e) => {
          e.preventDefault();
          output.value = generateFlake(collect(spec));
          document.getElementById("output").scrollIntoView({ behavior: "smooth" });
        });
      '';

    html =
      # html
      ''
        <!doctype html>
        <html data-theme="navy">
        <head>
          <meta charset="utf-8">
          <title>${title}</title>
          <link rel="stylesheet" href="styles.css">
        </head>
        <body>
          <div class="topbar">
            <h1>${title}</h1>
            <div class="theme-switcher">
              <span>Theme</span>
              <button class="theme-btn" data-t="light" title="Light"></button>
              <button class="theme-btn" data-t="rust"  title="Rust"></button>
              <button class="theme-btn" data-t="coal"  title="Coal"></button>
              <button class="theme-btn active" data-t="navy"  title="Navy"></button>
              <button class="theme-btn" data-t="ayu"   title="Ayu"></button>
            </div>
          </div>
          <div class="form-wrapper">
            <form id="form"></form>
            <button id="fab" title="Generate Nix">⚡ Generate</button>
          </div>
          <div class="btn-row">
            <button id="submit">Generate Nix</button>
            <button id="copy" type="button">Copy</button>
            <button id="download" type="button">Download Flake</button>
            <span class="copy-msg" id="copy-msg">Copied!</span>
          </div>
          <div class="output-section">
            <h2>Result</h2>
            <textarea id="output" readonly spellcheck="false"></textarea>
          </div>
          <script src="script.js"></script>
        </body>
        </html>
      '';
  in
    pkgs.linkFarm "options-form" [
      {
        name = "index.html";
        path = pkgs.writeText "index.html" html;
      }
      {
        name = "styles.css";
        path = pkgs.writeText "styles.css" css;
      }
      {
        name = "script.js";
        path = pkgs.writeText "script.js" js;
      }
    ];

  # ── Layer 3: convenience combinator (backward-compatible) ─────────────────
  mkOptionsForm = args:
    mkWebPage {
      formSpec = mkFormSpec args;
    };

  # ── Layer 4: Build Core combined specs for coreBuilder ────────────────────
  # Returns a single JSON object mapping NF name (lowercase) -> { rootAttr, spec }
  mkCoreBuilderSpecs = nfList:
    builtins.toJSON (
      builtins.listToAttrs (
        map (nf: {
          name = nf.name;
          value = {
            rootAttr = nf.rootAttr;
            spec = builtins.fromJSON (mkFormSpec nf.formArgs).jsonSpec;
          };
        })
        nfList
      )
    );
  # nfList: list of { name :: string, rootAttr :: string, formArgs :: mkFormSpec-args }
  mkCoreBuilderScript = nfList: let
    specsJson = builtins.toJSON (
      builtins.listToAttrs (
        map (nf: {
          name = nf.name;
          value = {
            rootAttr = nf.rootAttr;
            spec = builtins.fromJSON (mkFormSpec nf.formArgs).jsonSpec;
          };
        })
        nfList
      )
    );
  in
    pkgs.writeText "nf-specs.js" ''
      window.NF_SPECS = ${specsJson};
    '';
in {
  inherit mkFormSpec mkWebPage mkOptionsForm mkCoreBuilderScript;

  hssForm = mkOptionsForm {
    modulePath = ../modules/4g/hss-config.nix;
    optionPath = ["hss"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "HSS options";
  };

  sgwcForm = mkOptionsForm {
    modulePath = ../modules/4g/sgwc-config.nix;
    optionPath = ["sgwc"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "SGW-C options";
  };

  sgwuForm = mkOptionsForm {
    modulePath = ../modules/4g/sgwu-config.nix;
    optionPath = ["sgwu"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "SGW-U options";
  };

  mmeForm = mkOptionsForm {
    modulePath = ../modules/4g/mme-config.nix;
    optionPath = ["mme"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "MME options";
  };

  amfForm = mkOptionsForm {
    modulePath = ../modules/5g/amf-config.nix;
    optionPath = ["amf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "AMF options";
  };

  ausfForm = mkOptionsForm {
    modulePath = ../modules/5g/ausf-config.nix;
    optionPath = ["ausf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "AUSF options";
  };

  bsfForm = mkOptionsForm {
    modulePath = ../modules/5g/bsf-config.nix;
    optionPath = ["bsf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "BSF options";
  };

  nrfForm = mkOptionsForm {
    modulePath = ../modules/5g/nrf-config.nix;
    optionPath = ["nrf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "NRF options";
  };

  pcfForm = mkOptionsForm {
    modulePath = ../modules/5g/pcf-config.nix;
    optionPath = ["pcf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "PCF options";
  };

  scpForm = mkOptionsForm {
    modulePath = ../modules/5g/scp-config.nix;
    optionPath = ["scp"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "SCP options";
  };

  smfForm = mkOptionsForm {
    modulePath = ../modules/5g/smf-config.nix;
    optionPath = ["smf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "SMF options";
  };

  udmForm = mkOptionsForm {
    modulePath = ../modules/5g/udm-config.nix;
    optionPath = ["udm"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "UDM options";
  };

  udrForm = mkOptionsForm {
    modulePath = ../modules/5g/udr-config.nix;
    optionPath = ["udr"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "UDR options";
  };

  upfForm = mkOptionsForm {
    modulePath = ../modules/5g/upf-config.nix;
    optionPath = ["upf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "UPF options";
  };

  nssfForm = mkOptionsForm {
    modulePath = ../modules/5g/nssf-config.nix;
    optionPath = ["nssf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "NSSF options";
  };

  pcrfForm = mkOptionsForm {
    modulePath = ../modules/5g/pcrf-config.nix;
    optionPath = ["pcrf"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "PCRF options";
  };

  sepp1Form = mkOptionsForm {
    modulePath = ../modules/5g/sepp1-config.nix;
    optionPath = ["sepp1"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "SEPP1 options";
  };

  sepp2Form = mkOptionsForm {
    modulePath = ../modules/5g/sepp2-config.nix;
    optionPath = ["sepp2"];
    extraArgs = {fltr = {filterNullsRecursive = x: x;};};
    title = "SEPP2 options";
  };
}
