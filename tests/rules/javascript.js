// Bilerek hatali ornekler: yalnizca kurallari denemek icin. Calistirmayin.
function sql(db, req) {
  // ruleid: oss-js-sql-injection
  db.query("SELECT * FROM users WHERE id = " + req.params.id);
  // ruleid: oss-js-sql-injection
  db.query(`SELECT * FROM users WHERE id = ${req.params.id}`);
  // ok: oss-js-sql-injection
  db.query("SELECT * FROM users WHERE id = $1", [req.params.id]);
}

function dom(el, value) {
  // ruleid: oss-js-xss
  el.innerHTML = value;
  // ok: oss-js-xss
  el.innerHTML = DOMPurify.sanitize(value);
  // ok: oss-js-xss
  el.textContent = value;
}

function reflected(req, res) {
  // ruleid: oss-js-reflected-xss
  res.send("<h1>" + req.query.q + "</h1>");
  // ok: oss-js-reflected-xss
  res.send("<h1>" + escapeHtml(req.query.q) + "</h1>");
}

function cmd(host) {
  // ruleid: oss-js-command-injection
  child_process.exec("ping " + host);
  // ruleid: oss-js-command-injection
  exec(`ping ${host}`);
  // ok: oss-js-command-injection
  execFile("ping", [host]);
  // ok: oss-js-command-injection
  /a/.exec("b" + host);
}

// ruleid: oss-js-tls-verify-off
const bad = new https.Agent({ rejectUnauthorized: false });
// ok: oss-js-tls-verify-off
const good = new https.Agent({ rejectUnauthorized: true });

function cookies(res, t) {
  // ruleid: oss-js-insecure-cookie
  res.cookie("sid", t, { httpOnly: false });
  // ok: oss-js-insecure-cookie
  res.cookie("sid", t, { httpOnly: true, secure: true, sameSite: "lax" });
}

function token(t, key) {
  // ruleid: oss-js-jwt-no-verify
  jwt.verify(t, key, { algorithms: ["none"] });
  // ok: oss-js-jwt-no-verify
  jwt.verify(t, key, { algorithms: ["HS256"] });
}

function invoice(req) {
  // ruleid: oss-js-idor
  Invoice.findById(req.params.id);
  // ok: oss-js-idor
  Invoice.findOne({ _id: req.params.id, owner: req.user.id });
}

function store(password, body) {
  // ruleid: oss-js-weak-password-hash
  crypto.createHash("md5").update(password).digest("hex");
  // ok: oss-js-weak-password-hash
  crypto.createHash("sha256").update(body).digest("hex");
}
