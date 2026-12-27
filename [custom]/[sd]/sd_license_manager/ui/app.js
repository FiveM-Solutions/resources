(function () {
  var booted = false;
  var devMode = !window.invokeNative;

  // ---- dev-mode mock backend, so this previews in a plain browser too ----
  var MOCK_CITIZENS = [
    { citizenid: "ABC12345", name: "John Doe", online: true, licenseCount: 2 },
    { citizenid: "XYZ98765", name: "Jane Smith", online: false, licenseCount: 1 },
  ];
  var MOCK_LICENSES = {
    ABC12345: [
      { type: "driver", label: "Driver License", active: true },
      { type: "weapon", label: "Weapon License", active: false },
      { type: "business", label: "Business License", active: false },
      { type: "hunting", label: "Hunting License", active: false },
      { type: "fishing", label: "Fishing License", active: true },
      { type: "pilot", label: "Pilot License", active: false },
    ],
    XYZ98765: [
      { type: "driver", label: "Driver License", active: false },
      { type: "weapon", label: "Weapon License", active: false },
      { type: "business", label: "Business License", active: true },
      { type: "hunting", label: "Hunting License", active: false },
      { type: "fishing", label: "Fishing License", active: false },
      { type: "pilot", label: "Pilot License", active: false },
    ],
  };
  var MOCK_HISTORY = {
    ABC12345: [
      { label: "Driver License", action: "give", actor: "Jane Smith (Officer)", createdAt: Date.now() - 86400000 },
    ],
    XYZ98765: [],
  };

  function mockFetch(event, data) {
    if (event === "searchCitizens") {
      var term = ((data && data.term) || "").toLowerCase();
      var all = MOCK_CITIZENS.filter(function (c) {
        return (
          term === "" ||
          c.name.toLowerCase().indexOf(term) !== -1 ||
          c.citizenid.toLowerCase().indexOf(term) !== -1
        );
      });
      return { results: all, hasMore: false, offset: all.length };
    }
    if (event === "getCitizenLicenses") {
      var cid = data && data.citizenid;
      var list = MOCK_LICENSES[cid];
      if (!list) return { ok: false, message: "Citizen not found." };
      return { ok: true, licenses: list, online: cid === "ABC12345" };
    }
    if (event === "getAuditLog") {
      return MOCK_HISTORY[data && data.citizenid] || [];
    }
    if (event === "setLicense") {
      var list2 = MOCK_LICENSES[data.citizenid] || [];
      for (var i = 0; i < list2.length; i++) {
        if (list2[i].type === data.type) list2[i].active = data.action === "give";
      }
      return {
        ok: true,
        message:
          (data.action === "give" ? "Gave " : "Removed ") +
          data.type +
          (data.action === "give" ? " to " : " from ") +
          data.citizenid +
          ".",
      };
    }
    if (event === "setTyping") return { ok: true };
    return null;
  }

  function fetchData(event, data) {
    if (typeof window.fetchNui === "function") {
      return Promise.resolve(window.fetchNui(event, data));
    }
    return Promise.resolve(mockFetch(event, data));
  }

  function notify(title, content, type) {
    if (typeof window.SendNotification === "function") {
      window.SendNotification({ title: title, content: content, type: type });
    }
  }

  // ---- theme ----
  function applyTheme(s) {
    if (!s) return;
    var theme = (s.display && s.display.theme) || s.theme;
    if (theme === "light" || theme === "dark") {
      document.body.setAttribute("data-theme", theme);
    }
  }

  function initSettings() {
    if (typeof window.GetSettings === "function") {
      Promise.resolve(window.GetSettings())
        .then(applyTheme)
        .catch(function () {});
    } else if (window.matchMedia) {
      var dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
      document.body.setAttribute("data-theme", dark ? "dark" : "light");
    }
    if (typeof window.OnSettingsChange === "function") {
      window.OnSettingsChange(applyTheme);
    }
  }

  // ---- app state ----
  var state = {
    view: "search", // 'search' | 'citizen'
    term: "",
    results: [],
    hasMore: false,
    offset: 0,
    loadingMore: false,
    citizen: null, // { citizenid, name, online, licenses, history }
    searching: false,
    busyType: null, // license type currently being given/revoked, for disabling its button
  };
  var searchTimer = null;
  var toastTimer = null;
  var searchRequestId = 0;

  function el(id) {
    return document.getElementById(id);
  }

  function escapeHtml(s) {
    return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) {
      return (
        { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[
          c
        ] || c
      );
    });
  }

  function showToast(message) {
    var node = el("toast");
    if (!node) return;
    node.textContent = message;
    node.classList.add("visible");
    if (toastTimer) clearTimeout(toastTimer);
    toastTimer = setTimeout(function () {
      node.classList.remove("visible");
    }, 2200);
  }

  function timeAgo(ms) {
    var diff = Math.max(0, Date.now() - ms);
    var mins = Math.floor(diff / 60000);
    if (mins < 1) return "just now";
    if (mins < 60) return mins + "m ago";
    var hours = Math.floor(mins / 60);
    if (hours < 24) return hours + "h ago";
    var days = Math.floor(hours / 24);
    return days + "d ago";
  }

  // ---- rendering ----
  function renderSearchResults() {
    if (state.searching) {
      return '<div class="empty">Searching…</div>';
    }
    if (state.results.length === 0) {
      return '<div class="empty">No citizens found.</div>';
    }
    var rows = state.results
      .map(function (c) {
        return (
          '<div class="result-row" data-cid="' +
          escapeHtml(c.citizenid) +
          '">' +
          '<div><div class="name"><span class="status-dot' +
          (c.online ? " online" : "") +
          '"></span>' +
          escapeHtml(c.name) +
          '</div><div class="cid">' +
          escapeHtml(c.citizenid) +
          "</div></div>" +
          '<div style="display:flex;align-items:center;gap:0.5rem;">' +
          (c.licenseCount > 0
            ? '<span class="count-badge">' + c.licenseCount + "</span>"
            : "") +
          '<span class="chev">›</span>' +
          "</div>" +
          "</div>"
        );
      })
      .join("");
    if (state.hasMore) {
      rows +=
        '<button class="link-btn load-more" id="loadMore"' +
        (state.loadingMore ? " disabled" : "") +
        ">" +
        (state.loadingMore ? "Loading…" : "Load more") +
        "</button>";
    }
    return rows;
  }

  function searchTemplate() {
    return (
      '<div class="app">' +
      '<header class="app-header">' +
      '<div><div class="title">Licenses</div>' +
      '<div class="subtitle">' +
      (state.term ? "Search results" : "All citizens") +
      "</div></div>" +
      "</header>" +
      '<input class="search-field" id="search" type="text" placeholder="Name or citizen ID" value="' +
      escapeHtml(state.term) +
      '" autocomplete="off" />' +
      '<section class="card"><div id="results">' +
      renderSearchResults() +
      "</div></section>" +
      "</div>"
    );
  }

  function renderLicenseRows() {
    if (!state.citizen || !state.citizen.licenses) return "";
    return state.citizen.licenses
      .map(function (lic) {
        var busy = state.busyType === lic.type;
        var btnClass = lic.active ? "pill-btn revoke" : "pill-btn";
        var btnLabel = lic.active ? "Revoke" : "Give";
        return (
          '<div class="license-row">' +
          '<div><div class="label">' +
          escapeHtml(lic.label) +
          '</div><div class="status' +
          (lic.active ? " active" : "") +
          '">' +
          (lic.active ? "Active" : "Not issued") +
          "</div></div>" +
          '<button class="' +
          btnClass +
          '" data-type="' +
          escapeHtml(lic.type) +
          '" data-action="' +
          (lic.active ? "remove" : "give") +
          '"' +
          (busy ? " disabled" : "") +
          ">" +
          (busy ? "…" : btnLabel) +
          "</button>" +
          "</div>"
        );
      })
      .join("");
  }

  function renderHistory() {
    var history = (state.citizen && state.citizen.history) || [];
    if (history.length === 0) {
      return '<div class="empty" style="padding:0.5rem 0;">No activity yet.</div>';
    }
    return history
      .map(function (h) {
        return (
          '<div class="history-row">' +
          '<div class="history-line">' +
          (h.action === "give" ? "Gave " : "Revoked ") +
          "<b>" +
          escapeHtml(h.label) +
          "</b></div>" +
          '<div class="history-meta">' +
          escapeHtml(h.actor) +
          " · " +
          timeAgo(h.createdAt) +
          "</div>" +
          "</div>"
        );
      })
      .join("");
  }

  function citizenTemplate() {
    var c = state.citizen || {};
    return (
      '<div class="app">' +
      '<header class="app-header">' +
      '<button class="back-btn visible" id="back">‹ Search</button>' +
      "</header>" +
      '<section class="card">' +
      '<div class="citizen-banner" style="padding: 0.8125rem 0;">' +
      '<div class="name">' +
      escapeHtml(c.name || c.citizenid) +
      "</div>" +
      '<div class="meta"><span class="status-dot' +
      (c.online ? " online" : "") +
      '"></span>' +
      escapeHtml(c.citizenid) +
      " · " +
      (c.online ? "Online now" : "Offline") +
      "</div>" +
      "</div>" +
      "</section>" +
      '<section class="card">' +
      '<div class="card-head"><span class="card-title">Licenses</span></div>' +
      '<div id="license-rows">' +
      renderLicenseRows() +
      "</div>" +
      "</section>" +
      '<section class="card">' +
      '<div class="card-head"><span class="card-title">Recent Activity</span></div>' +
      '<div id="history-rows">' +
      renderHistory() +
      "</div>" +
      "</section>" +
      '<p class="hint">Giving or revoking a license updates it immediately - it appears on the citizen\'s ID app right away.</p>' +
      "</div>"
    );
  }

  function render() {
    var root = el("root");
    if (!root) return;
    root.innerHTML =
      (state.view === "citizen" ? citizenTemplate() : searchTemplate()) +
      '<div class="toast" id="toast"></div>';
    bind();
  }

  // Updates ONLY the results list inside the search view, never touching the
  // <input> itself - a full render() would reset its value/caret/focus mid-typing.
  function updateResults() {
    var container = el("results");
    if (!container) return;
    container.innerHTML = renderSearchResults();
    bindResultRows();
  }

  function bindResultRows() {
    var rows = document.querySelectorAll(".result-row");
    for (var i = 0; i < rows.length; i++) {
      rows[i].addEventListener("click", function (e) {
        openCitizen(e.currentTarget.getAttribute("data-cid"));
      });
    }
    var loadMore = el("loadMore");
    if (loadMore) {
      loadMore.addEventListener("click", function () {
        loadNextPage();
      });
    }
  }

  // ---- data flow ----
  // term === '' browses every citizen, paged; anything else filters by it. Either way this always
  // starts a FRESH page 1 - loadNextPage() below is what appends further pages of the same term.
  function runSearch(term) {
    state.term = term;
    state.offset = 0;
    state.hasMore = false;
    state.searching = true;
    updateResults();

    var requestId = ++searchRequestId;
    fetchData("searchCitizens", { term: term, offset: 0 }).then(function (res) {
      if (requestId !== searchRequestId) return; // a newer search started meanwhile
      state.searching = false;
      state.results = (res && res.results) || [];
      state.hasMore = !!(res && res.hasMore);
      state.offset = (res && res.offset) || state.results.length;
      updateResults();
    });
  }

  function loadNextPage() {
    if (state.loadingMore || !state.hasMore) return;
    state.loadingMore = true;
    updateResults();

    var requestId = searchRequestId;
    fetchData("searchCitizens", { term: state.term, offset: state.offset }).then(
      function (res) {
        if (requestId !== searchRequestId) return;
        state.loadingMore = false;
        state.results = state.results.concat((res && res.results) || []);
        state.hasMore = !!(res && res.hasMore);
        state.offset = (res && res.offset) || state.offset;
        updateResults();
      }
    );
  }

  function openCitizen(citizenid) {
    Promise.all([
      fetchData("getCitizenLicenses", { citizenid: citizenid }),
      fetchData("getAuditLog", { citizenid: citizenid }),
    ]).then(function (both) {
      var res = both[0];
      var history = both[1];
      if (!res || !res.ok) {
        showToast((res && res.message) || "Could not load that citizen.");
        return;
      }
      state.view = "citizen";
      state.citizen = {
        citizenid: citizenid,
        name:
          (state.results.filter(function (r) {
            return r.citizenid === citizenid;
          })[0] || {}).name || citizenid,
        online: res.online,
        licenses: res.licenses,
        history: history || [],
      };
      render();
    });
  }

  function setLicense(licenseType, action) {
    if (!state.citizen) return;
    state.busyType = licenseType;
    render();

    fetchData("setLicense", {
      citizenid: state.citizen.citizenid,
      type: licenseType,
      action: action,
    }).then(function (res) {
      state.busyType = null;
      if (!res || !res.ok) {
        showToast((res && res.message) || "That didn't work.");
        render();
        return;
      }
      state.citizen.licenses = state.citizen.licenses.map(function (lic) {
        if (lic.type === licenseType) {
          return { type: lic.type, label: lic.label, active: action === "give" };
        }
        return lic;
      });
      state.citizen.history = [
        {
          label:
            (state.citizen.licenses.filter(function (l) {
              return l.type === licenseType;
            })[0] || {}).label || licenseType,
          action: action,
          actor: "You",
          createdAt: Date.now(),
        },
      ].concat(state.citizen.history || []);
      render();
      showToast(res.message);
      notify("Licenses", res.message, action === "give" ? "success" : "error");
    });
  }

  // Tells our own client.lua (see 'setTyping' in client.lua) to block movement/combat/weapon-slot
  // controls while this box has focus, so letters like W/A/S/D don't also move or act the ped.
  function setTyping(isTyping) {
    fetchData("setTyping", { typing: isTyping });
  }

  function bind() {
    if (state.view === "search") {
      var input = el("search");
      if (input) {
        input.addEventListener("input", function (e) {
          var value = e.target.value;
          if (searchTimer) clearTimeout(searchTimer);
          searchTimer = setTimeout(function () {
            runSearch(value);
          }, 300);
        });
        input.addEventListener("focus", function () {
          setTyping(true);
        });
        input.addEventListener("blur", function () {
          setTyping(false);
        });
        input.focus();
        var caret = input.value.length;
        input.setSelectionRange(caret, caret);
      }
      bindResultRows();
    } else {
      var back = el("back");
      if (back) {
        back.addEventListener("click", function () {
          state.view = "search";
          state.citizen = null;
          render();
        });
      }
      var buttons = document.querySelectorAll("#license-rows .pill-btn");
      for (var j = 0; j < buttons.length; j++) {
        buttons[j].addEventListener("click", function (e) {
          var btn = e.currentTarget;
          setLicense(btn.getAttribute("data-type"), btn.getAttribute("data-action"));
        });
      }
    }
  }

  function boot() {
    if (booted) return;
    booted = true;
    render();
    initSettings();
    runSearch(""); // browse everyone by default, no need to type anything first
  }

  window.addEventListener("message", function (e) {
    if (e.data === "componentsLoaded") boot();
  });

  // Belt and suspenders: if the app is ever torn down (app switched away from, phone closed)
  // while the box still had focus, make sure movement doesn't stay blocked.
  window.addEventListener("beforeunload", function () {
    setTyping(false);
  });

  if (devMode) {
    document.documentElement.style.visibility = "visible";
    document.body.style.visibility = "visible";
    boot();
  }
})();
