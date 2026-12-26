const get_html_tag_by_id = id => document.getElementById(id);

const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));

const pretty = value => value ? new Date(value).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' }) : '—';

const status_label = status => status.replace('-', ' ');

function render(jobs) {
  get_html_tag_by_id('total').textContent = jobs.length;
  get_html_tag_by_id('running').textContent = jobs.filter(j => j.status === 'running').length;
  get_html_tag_by_id('completed').textContent = jobs.filter(j => j.status === 'completed').length;
  get_html_tag_by_id('scheduled').textContent = jobs.filter(j => j.status === 'scheduled' || j.status === 'queued').length;
  get_html_tag_by_id('jobCount').textContent = jobs.length;

  if (!jobs.length) { 
    get_html_tag_by_id('jobList').innerHTML = '<div class="empty"><div class="empty-icon">✳</div><h3>Your queue is looking quiet</h3><p>Create your first job to see it appear here.</p></div>'; 
    return; 
  }

  get_html_tag_by_id('jobList').innerHTML = jobs.map(j => 
    `<article class="job-row">
      <div class="job-symbol ${esc(j.status)}">
        ${j.status === 'completed' ? '✓' : j.status === 'failed' ? '!' : j.status === 'running' ? '↻' : '◷'}
      </div>
      <div class="job-info">
        <strong>${esc(j.name)}</strong>
        <small>${esc(j.type === 'recurring-run' ? 'Recurring run' : j.type)} · ${esc(pretty(j.createdAt))}</small>
        ${j.error ? `<small class="error-text">${esc(j.error)}</small>` : ''}
      </div>
      <div class="job-right"><span class="pill ${esc(j.status)}">${esc(status_label(j.status))}</span><button class="delete-button" data-delete="${esc(j.id)}" title="Delete job" aria-label="Delete ${esc(j.name)}">×</button>
      </div>
    </article>`
  ).join('');
}

async function refresh() {
  try { 
    const response = await fetch('/api/jobs'); 
    render(await response.json()); 
  } catch (_) {} 
}

document.querySelectorAll('input[name="scheduleType"]').forEach(input => input.addEventListener('change', () => {
    const type = document.querySelector('input[name="scheduleType"]:checked').value;

    get_html_tag_by_id('laterField').classList.toggle('hidden', type !== 'later'); 

    get_html_tag_by_id('repeatField').classList.toggle('hidden', type !== 'repeat');
  })
);

get_html_tag_by_id('jobForm').addEventListener('submit', async event => {
  event.preventDefault(); 

  get_html_tag_by_id('formError').textContent = '';

  const type = document.querySelector('input[name="scheduleType"]:checked').value;

  const body = { 
    name: get_html_tag_by_id('name').value, 
    payload: { 
      message: get_html_tag_by_id('message').value
    } 
  };

  if (type === 'later') {
    if (!get_html_tag_by_id('runAt').value) {
      get_html_tag_by_id('formError').textContent = 'Choose a date and time.'; 
      return; 
    }
    body.runAt = new Date(get_html_tag_by_id('runAt').value).toISOString(); 
  }

  if (type === 'repeat') body.cronExpression = get_html_tag_by_id('cronExpression').value.trim();

  const button = event.submitter; button.disabled = true; button.innerHTML = 'Creating…';

  try {
    const response = await fetch('/api/jobs', { 
      method: 'POST', 
      headers: { 'Content-Type': 'application/json' }, 
      body: JSON.stringify(body) 
    }); 

    const result = await response.json(); 

    if (!response.ok) throw new Error(result.error || 'Could not create job'); 

    get_html_tag_by_id('jobForm').reset(); 
    get_html_tag_by_id('laterField').classList.add('hidden'); 
    get_html_tag_by_id('repeatField').classList.add('hidden'); 

    await refresh();

  } catch (error) { 

    get_html_tag_by_id('formError').textContent = error.message;

  } finally { 

    button.disabled = false; 
    button.innerHTML = 'Create job <span>↗</span>'; 
    
  }

});

get_html_tag_by_id('jobList').addEventListener('click', async event => { 
  const button = event.target.closest('[data-delete]'); 
  if (!button) return; 

  await fetch('/api/jobs/' + encodeURIComponent(button.dataset.delete), { 
    method: 'DELETE' 
  }); 

  refresh(); 
});

get_html_tag_by_id('refresh').addEventListener('click', refresh); 

refresh();

// setInterval(refresh, 3000);