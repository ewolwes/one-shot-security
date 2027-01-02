// Bot kontrolu: gecis cerezi, kontrol sayfasi ve Cloudflare Turnstile dogrulamasi.
// Ayarlar lib/shield.sh tarafindan uretilen config.js dosyasindan gelir.
import crypto from 'crypto';
import cfg from 'config.js';

const VERIFY = 'https://challenges.cloudflare.com/turnstile/v0/siteverify';
const TEXT = {
    tr: {
        title: 'Kısa bir kontrol', wait: 'Tarayıcınız kontrol ediliyor. Birkaç saniye sürer.',
        fail: 'Kontrol tamamlanamadı. Sayfayı yenileyin.', https: 'Bu kontrol yalnız HTTPS üzerinden çalışır.',
        noscript: 'Devam etmek için JavaScript açık olmalı.', field: 'Bilgileri kontrol edin',
        user: n => `Kullanıcı adı ${n} karakter olmalı` + (cfg.userChars === 'ascii' ? '; harf, rakam ve . _ @ + - kullanılabilir.' : '.'),
        pass: n => `Parola ${n} karakter olmalı.`, back: 'Geri dön',
    },
    en: {
        title: 'Quick check', wait: 'Checking your browser. This takes a few seconds.',
        fail: 'The check did not finish. Please reload the page.', https: 'This check only works over HTTPS.',
        noscript: 'Please turn on JavaScript to continue.', field: 'Please check your details',
        user: n => `The user name must have ${n} characters` + (cfg.userChars === 'ascii' ? '; letters, digits and . _ @ + - are allowed.' : '.'),
        pass: n => `The password must have ${n} characters.`, back: 'Go back',
    },
};

const now = () => Math.floor(Date.now() / 1000);
const sign = text => crypto.createHmac('sha256', cfg.key).update(text).digest('hex');
const sha256 = text => crypto.createHash('sha256').update(text).digest('hex');
const wantsPage = r => /text\/html/.test(r.headersIn.Accept || '');

function same(a, b) {
    let diff = a.length ^ b.length;
    for (let i = 0; i < b.length; i++) { diff |= (a.charCodeAt(i) || 0) ^ b.charCodeAt(i); }
    return diff === 0;
}

// Imza adrese, sureye ve ise baglidir: cerez baska adreste veya baska is icin gecmez.
const stamp = (r, kind, until) => `${until}.${sign(`${kind}|${until}|${r.variables.remote_addr}`)}`;
function valid(r, kind, value) {
    const until = parseInt(value, 10);
    return until > now() && same(value, stamp(r, kind, until));
}

// nginx degiskeni: istek kontrol sayfasina gidecekse "1".
function gate(r) {
    return valid(r, 'pass', r.variables.cookie_oss_check || '') ? '' : '1';
}

function html(r, status, title, body, script) {
    const nonce = r.variables.request_id; // 128 bit, her istekte yeni
    const cf = 'https://challenges.cloudflare.com';
    r.headersOut['Content-Type'] = 'text/html; charset=utf-8';
    r.headersOut['Cache-Control'] = 'no-store';
    r.headersOut['Content-Security-Policy'] = `default-src 'none'; style-src 'nonce-${nonce}'; script-src 'nonce-${nonce}' ${cf}; ` +
        `frame-src ${cf}; connect-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'self'`;
    r.return(status, `<!doctype html><html lang="${lang(r)}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<meta name="robots" content="noindex"><title>${title}</title><style nonce="${nonce}">
:root{color-scheme:light dark}body{margin:0;min-height:100vh;display:grid;place-items:center;font:17px/1.5 system-ui,sans-serif}
main{max-width:26rem;padding:2rem;text-align:center}h1{font-size:1.5rem}a{color:inherit}#w{min-height:65px;margin-top:1.5rem}
</style></head><body><main><h1>${title}</h1>${body}</main>${(script || '').replace(/<script/g, `<script nonce="${nonce}"`)}</body></html>`);
}
const lang = r => (/^tr/i.test(r.headersIn['Accept-Language'] || '') ? 'tr' : 'en');

function page(r) {
    const t = TEXT[lang(r)];
    r.headersOut['X-Oneshot'] = 'check';
    if (!wantsPage(r)) {
        r.headersOut['Content-Type'] = 'application/json';
        r.return(403, '{"error":"browser_check_required"}');
        return;
    }
    const common = `<script>const say=m=>{document.getElementById('m').textContent=m};
const done=async v=>{try{const a=await fetch('/.oneshot/verify',{method:'POST',body:v});
if(a.ok)location.assign(location.pathname+location.search);else say(${JSON.stringify(t.fail)})}catch(e){say(${JSON.stringify(t.fail)})}};</script>`;
    const turnstile = `<script>window.ready=()=>turnstile.render('#w',{sitekey:${JSON.stringify(cfg.siteKey)},callback:done,
'error-callback':()=>{say(${JSON.stringify(t.fail)});return true}});</script>
<script src="https://challenges.cloudflare.com/turnstile/v0/api.js?onload=ready&render=explicit" async defer></script>`;
    // Yerlesik kontrol: tarayici, ozeti 0000 ile baslayan bir sayi arar.
    const builtin = `<script>(async()=>{if(!window.crypto||!crypto.subtle)return say(${JSON.stringify(t.https)});
const c='${stamp(r, 'work', now() + 300)}',e=new TextEncoder();
for(let n=0;;n+=256){const h=await Promise.all(Array.from({length:256},(_,i)=>crypto.subtle.digest('SHA-256',e.encode(c+'.'+(n+i)))));
const i=h.findIndex(x=>{const b=new Uint8Array(x);return !b[0]&&!b[1]});if(i>=0)return done(c+'.'+(n+i))}})();</script>`;
    html(r, 403, t.title, `<p id="m">${t.wait}</p><div id="w"></div><noscript>${t.noscript}</noscript>`, common + (cfg.siteKey ? turnstile : builtin));
}

async function human(r, answer) {
    if (!cfg.siteKey) {
        const m = /^(\d+\.[0-9a-f]{64})\.\d{1,12}$/.exec(answer);
        return m !== null && valid(r, 'work', m[1]) && sha256(answer).startsWith('0000');
    }
    if (!answer || answer.length > 2048) { return false; }
    const reply = await ngx.fetch(VERIFY, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ secret: cfg.secret, response: answer, remoteip: r.variables.remote_addr }),
    });
    const result = await reply.json();
    if (!result.success) { r.error(`oneshot check refused: ${result['error-codes']}`); }
    return result.success === true;
}

async function verify(r) {
    let ok = false;
    try { ok = r.method === 'POST' && await human(r, r.requestText || ''); } catch (e) { r.error(`oneshot check failed: ${e.message}`); }
    if (ok) {
        const age = cfg.minutes * 60;
        r.headersOut['Set-Cookie'] = [`oss_check=${stamp(r, 'pass', now() + age)}; Path=/; Max-Age=${age}; Secure; HttpOnly; SameSite=Lax`];
    }
    r.return(ok ? 204 : 403);
}

function field(r) {
    const t = TEXT[lang(r)];
    const user = t.user(cfg.userLength), pass = t.pass(cfg.passLength);
    if (wantsPage(r)) {
        html(r, 422, t.field, `<p>${user}</p><p>${pass}</p><p><a href="${r.variables.oss_path.replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`)}">${t.back}</a></p>`);
    } else {
        r.headersOut['Content-Type'] = 'application/json';
        r.return(422, JSON.stringify({ error: 'invalid_login_field', user, password: pass }));
    }
}

export default { gate, page, verify, field };
