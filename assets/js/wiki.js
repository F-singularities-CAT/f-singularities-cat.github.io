(() => {
  'use strict';
  const el = id => document.getElementById(id);
  const form = el('listing');
  const fields = form.elements;
  form.hidden = false;
  fields.updated.value = new Date().toISOString().slice(0,10);
  form.addEventListener('input', () => {
    el('proposal').hidden = true;
    for (const field of fields) field.setCustomValidity('');
  });
  form.addEventListener('submit', event => {
    event.preventDefault();
    const data = Object.fromEntries(Array.from(new FormData(form), ([k,v]) => [k,v.trim()]));
    for (const field of fields) {
      if (field.required && !field.value.trim()) field.setCustomValidity('Please enter a value.');
    }
    const open = data.status === 'Open to collaborators';
    if (open && !data.contact && !data.join_url)
      fields.contact.setCustomValidity('Enter a public email or a sign-up link.');
    if (data.join_url) {
      try {
        const link = new URL(data.join_url);
        if (link.protocol !== 'https:' || link.username || link.password) throw Error();
      } catch { fields.join_url.setCustomValidity('Use a public HTTPS address without credentials.'); }
    }
    if (!form.reportValidity()) return;
    const id = 'FSCA-PJ-' + String(Number(form.dataset.last || 0)+1).padStart(3,'0');
    const record = {section:'wiki', title:data.title, description:data.description,
      authors:[data.organizer], members:data.members.split('\n').map(s=>s.trim()).filter(Boolean),
      topics:data.topics.split(','), status:data.status, updated:data.updated, needs:data.needs};
    if (data.contact) record.contact = data.contact;
    if (data.join_url) record.join_url = data.join_url;
    el('markdown').textContent = ['---',...Object.entries(record).map(([key,value]) =>
      key + ': ' + JSON.stringify(value).replaceAll('{','\\u007b')), '---',''].join('\n');
    el('download').dataset.name = id + '.md';
    const github = el('new-file');
    if (github) github.href = github.dataset.root + '/new/main/_records/?filename=' + id + '.md';
    el('sample-title').textContent = data.title;
    el('sample-details').textContent = [data.status,fields.topics.selectedOptions[0].text,data.updated,data.organizer,...record.members].join(' · ');
    el('sample-summary').textContent = data.description;
    el('sample-needs').textContent = data.needs;
    el('sample-join').hidden = !open;
    if (open) el('sample-join').href = data.join_url || 'mailto:' + encodeURIComponent(data.contact).replace('%40','@') + '?subject=Join%20' + id;
    el('proposal').hidden = false;
    el('proposal').focus();
  });
})();
