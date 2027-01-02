// A phone keeps an open tab for days and brings back the old copy of the game without asking for a new one.
// So the page asks: version.txt is never kept. On opening it changes to the newest version by itself; while playing it only offers it.
(() => {
	const files = ['./', 'index.js', 'index.wasm', 'index.pck'];
	const newest = async () => {
		try {
			const r = await fetch('version.txt', { cache: 'no-store' });
			return r.ok ? (await r.text()).trim() : BUILD;
		} catch (e) { return BUILD; } // no connection: play on
	};
	const bar = (text, tap) => {
		document.getElementById('newest')?.remove();
		const b = document.createElement('button');
		b.id = 'newest';
		b.textContent = text;
		b.style.cssText = 'position:fixed;z-index:9;left:50%;top:38%;transform:translateX(-50%);max-width:90vw;padding:14px 20px;font:600 17px sans-serif;color:#201a14;background:#d4aa58;border:2px solid #201a14;border-radius:8px';
		if (tap) b.onclick = tap;
		document.body.append(b);
		return b;
	};
	const change = async (to) => {
		bar('Loading the new version…');
		sessionStorage.setItem('newest', to); // tried once, so that it can never go round in circles
		try {
			for (const f of files) { // the browser's own copies become the new ones
				const r = (await fetch(f, { cache: 'no-cache' })).body.getReader();
				while (!(await r.read()).done);
			}
		} catch (e) { /* the page loads them again anyway */ }
		location.reload();
	};
	let offered = '';
	const look = async (opening) => {
		const to = await newest();
		if (to === BUILD || (opening && sessionStorage.getItem('newest') === to)) return;
		if (opening) return change(to);
		if (offered === to) return;
		offered = to;
		const b = bar('A new version is ready. Tap to load it.', () => change(to));
		setTimeout(() => { if (b.onclick) b.remove(); }, 15000);
	};
	addEventListener('DOMContentLoaded', () => look(true));
	document.addEventListener('visibilitychange', () => { if (!document.hidden) look(false); });
	setInterval(() => { if (!document.hidden) look(false); }, 600000);
})();
