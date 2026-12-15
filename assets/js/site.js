/* Native controls and local search. No visitor data is sent to a third party. */
(() => {
  'use strict';
  const one = (s, root = document) => root.querySelector(s);
  const all = (s, root = document) => Array.from(root.querySelectorAll(s));
  const params = new URLSearchParams(location.search);
  const menu = one('.menu');
  const nav = one('#nav');
  function toggle(open) {
    menu.setAttribute('aria-expanded', String(open));
    menu.setAttribute('aria-label', open ? 'Close navigation' : 'Open navigation');
    nav.classList.toggle('open', open);
  }
  menu.hidden = false;
  document.body.classList.add('enhanced');
  menu.addEventListener('click', event => {
    const open = !nav.classList.contains('open');
    toggle(open);
    if (open && event.detail === 0) one('a', nav).focus();
  });
  document.addEventListener('click', e => { if (!e.target.closest('.mast')) toggle(false); });
  const form = one('[data-search-form]');
  const suggestions = one('.suggestions');
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
      if (nav.classList.contains('open')) { toggle(false); menu.focus(); }
      if (suggestions) suggestions.hidden = true;
    }
    if (e.key === '/' && !e.ctrlKey && !e.metaKey && !e.altKey &&
        !e.target.closest('input,select,textarea,[contenteditable]')) {
      e.preventDefault();
      if (form) form.elements.q.focus();
      else one('.magnifier').click();
    }
  });
  const normalize = value => String(value || '').normalize('NFKD').replace(/\p{M}/gu, '')
    .toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim();
  const node = (tag, content, style) => {
    const el = document.createElement(tag);
    if (style) el.className = style;
    el.textContent = content;
    return el;
  };
  let index;
  function load() {
    if (!index) {
      const request = window.FSCA_PREVIEW ? Promise.resolve(window.FSCA_PREVIEW) :
        fetch(document.body.dataset.index).then(r => {
          if (!r.ok) throw Error('Missing search index');
          return r.json();
        });
      index = request.then(rows => rows.map(row => ({
        ...row, main: normalize([row.key, row.title].join(' ')),
        terms: normalize([row.title, row.key, row.description, row.status, row.text,
          ...(row.topics || [])].join(' '))
      })));
    }
    return index;
  }
  function matches(rows, query, topic, status, section) {
    const q = normalize(query);
    const words = q.split(' ');
    const score = r => !q ? 0 : normalize(r.title) === q ? 6 : r.main.includes(q) ? 5 :
      words.every(w => r.main.includes(w)) ? 4 : normalize(r.description).includes(q) ? 3 :
      r.terms.includes(q) ? 2 : 1;
    return rows.filter(row => (!section || section === row.area) &&
        (!topic || row.topics?.includes(topic)) && (!status || row.status === status) &&
        words.every(w => row.terms.includes(w)))
      .sort((a,b) => score(b) - score(a));
  }
  const resultLink = row => {
    const a = node('a', row.title);
    a.href = row.url;
    return a;
  };
  if (suggestions) {
    const input = form.elements.q;
    async function suggest() {
      if (!input.value.trim()) { suggestions.hidden = true; return; }
      try {
        const rows = await load();
        if (!input.value.trim() || document.activeElement !== input) return;
        const hits = matches(rows, input.value).slice(0, 4);
        suggestions.replaceChildren();
        for (const hit of hits) {
          const a = resultLink(hit);
          a.append(node('span', hit.label));
          suggestions.append(a);
        }
        const button = node('button', hits.length ? 'See all search results' : 'No matches. Try site search');
        button.type = 'submit';
        suggestions.append(button);
        suggestions.hidden = false;
      } catch { suggestions.hidden = true; }
    }
    input.addEventListener('input', suggest);
    input.addEventListener('focus', suggest);
    // Keep the list open through a pointer click, including touch browsers
    // that blur the search input before the link receives focus.
    document.addEventListener('pointerdown', e => {
      if (!form.contains(e.target)) suggestions.hidden = true;
    });
    form.addEventListener('focusout', e => {
      if (e.relatedTarget && !form.contains(e.relatedTarget)) suggestions.hidden = true;
    });
    form.addEventListener('keydown', e => {
      if (!['ArrowDown','ArrowUp'].includes(e.key) || suggestions.hidden) return;
      e.preventDefault();
      const items = [input, ...all('a,button',suggestions)];
      const step = e.key === 'ArrowDown' ? 1 : -1;
      items[(items.indexOf(e.target) + step + items.length) % items.length].focus();
    });
  }
  const filters = one('[data-filters]');
  if (filters) {
    const results = one('#results');
    const fields = all('[name]', filters);
    if (results) fields.unshift(form.elements.q);
    for (const field of fields) {
      field.value = params.get(field.name) || '';
      if (field.tagName === 'SELECT' && field.selectedIndex < 0) field.selectedIndex = 0;
    }
    const count = one('[data-count]');
    const reset = one('.reset');
    const empty = one('[data-empty]');
    const list = all('[data-key]');
    const update = (rows, changeUrl = true) => {
      const state = new URLSearchParams();
      for (const field of fields) if (field.value) state.set(field.name, field.value);
      const {q, topic, area, status} = Object.fromEntries(state);
      const hits = matches(rows, q, topic, status, area);
      if (results) {
        const fragment = document.createDocumentFragment();
        for (const row of hits) {
          const article = node('article', '', 'record');
          const h = node('h2', '');
          h.append(resultLink(row));
          const label = [row.label, row.status, row.status && !row.external && row.key].filter(Boolean).join(' · ');
          article.append(node('div', label, 'meta'), h, node('p',row.description));
          fragment.append(article);
        }
        results.replaceChildren(fragment);
      } else {
        const visible = new Set(hits.map(r => r.key));
        list.forEach(el => { el.hidden = !visible.has(el.dataset.key); });
        all('[data-group]').forEach(el => { el.hidden = !one('[data-key]:not([hidden])',el); });
        all('[data-intro]').forEach(el => { el.hidden = !!state.size; });
        const split = one('.article.split:not(.wiki-form)');
        if (split) split.hidden = !hits.length;
      }
      const n = hits.length;
      count.textContent = n + (n === 1 ? ' result' : ' results');
      count.hidden = !results && !state.size;
      reset.disabled = !state.size;
      empty.hidden = !!n;
      if (changeUrl && location.protocol !== 'file:') {
        history.replaceState(null, '', location.pathname + (state.size ? '?' + state : ''));
      }
    };
    load().then(indexRows => {
      const ids = new Set(list.map(el => el.dataset.key));
      const rows = results ? indexRows : indexRows.filter(r => ids.has(r.key));
      if (!results && !rows.some(r => r.topics?.length)) {
        const topic = one('[name="topic"]', filters);
        topic.value = '';
        topic.closest('label').hidden = true;
      }
      filters.hidden = false;
      fields.forEach(f => f.addEventListener('input', () => update(rows)));
      if (results) form.addEventListener('submit', e => { e.preventDefault(); update(rows); });
      for (const el of [reset,one('[data-clear]')]) el.addEventListener('click', () => {
        fields.forEach(f => { f.value = ''; }); update(rows); fields[0].focus();
      });
      update(rows, false);
    }).catch(() => {
      count.hidden = false;
      count.textContent = 'Search is temporarily unavailable. Browse the sections from the menu.';
    });
  }
  for (const button of all('[data-copy]')) {
    button.hidden = false;
    button.addEventListener('click', async () => {
      const source = document.getElementById(button.dataset.copy);
      const old = Array.from(button.childNodes).map(el => el.cloneNode(true));
      try { await navigator.clipboard.writeText(source.textContent); button.textContent = 'Copied'; }
      catch {
        const range = new Range();
        range.selectNodeContents(source);
        getSelection().removeAllRanges();
        getSelection().addRange(range);
        button.textContent = 'Selected for copying';
      }
      button.disabled = true;
      setTimeout(() => { button.replaceChildren(...old); button.disabled = false; }, 2200);
    });
  }
  for (const button of all('[data-save]')) {
    button.hidden = false;
    button.addEventListener('click', () => {
      const text = document.getElementById(button.dataset.save).textContent;
      const link = document.createElement('a');
      link.href = URL.createObjectURL(new Blob([text], {type:'text/plain;charset=utf-8'}));
      link.download = button.dataset.name;
      link.click();
      setTimeout(() => URL.revokeObjectURL(link.href), 1500);
    });
  }
  const draft = one('#draft');
  if (draft) {
    const prompt = one('#prompt');
    const output = one('#draft-output');
    const email = one('#mailto');
    const fields = draft.elements;
    const prompts = {
      literature: 'Include title, authors, publication status, a DOI or public link, and a sentence about relevance.',
      code: 'Include authors, a repository and commit link, toolchain, dependencies, and instructions. For Lean, name the declarations, the corresponding results, and any remaining gaps.',
      problems: 'Credit the originator and include the precise question, known cases, and references in a PDF.',
      correction: 'Give the identifier, version, page or passage, proposed correction, and a supporting reference.',
      people: 'Describe your request and specify which details you consent to share publicly.'
    };
    if (Object.hasOwn(prompts, params.get('type'))) fields.type.value = params.get('type');
    if (params.get('topic')) fields.topic.value = params.get('topic');
    if (!fields.topic.value) fields.topic.selectedIndex = 0;
    if (params.get('record')) {fields.type.value = 'correction'; fields.subject.value = params.get('record').slice(0,180);}
    draft.hidden = false;
    const refresh = () => {
      prompt.textContent = prompts[fields.type.value];
      output.hidden = true;
      for (const f of [fields.subject, fields.message]) {
        f.setCustomValidity(f.value && !f.value.trim() ? 'Enter text for this field.' : '');
      }
    };
    refresh();
    draft.addEventListener('input', refresh);
    draft.addEventListener('submit', e => {
      e.preventDefault();
      const subject = '[FSCA] ' + fields.type.selectedOptions[0].text + ' — ' + fields.subject.value.trim();
      const body = fields.topic.selectedOptions[0].text + '\n\n' + fields.message.value.trim();
      one('#message').textContent = subject + '\n' + body;
      if (email) email.href = email.href.split('?')[0] + '?subject=' + encodeURIComponent(subject) + '&body=' + encodeURIComponent(body);
      output.hidden = false;
      one('#message').focus();
    });
  }
})();
