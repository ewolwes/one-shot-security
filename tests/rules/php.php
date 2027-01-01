<?php
// Bilerek hatali ornekler: yalnizca kurallari denemek icin. Calistirmayin.
$id = $_GET["id"];
// ruleid: oss-php-sql-injection
mysqli_query($db, "SELECT * FROM users WHERE id = " . $id);
// ruleid: oss-php-sql-injection
$pdo->query("SELECT * FROM users WHERE id = $id");
// ok: oss-php-sql-injection
$pdo->query("SELECT * FROM users WHERE id = " . intval($id));
// ok: oss-php-sql-injection
$st = $pdo->prepare("SELECT * FROM users WHERE id = ?");

// ruleid: oss-php-xss
echo "<h1>" . $_GET["q"] . "</h1>";
// ok: oss-php-xss
echo "<h1>" . htmlspecialchars($_GET["q"]) . "</h1>";

// ruleid: oss-php-command-injection
system("ping " . $_GET["host"]);
// ok: oss-php-command-injection
system("ping " . escapeshellarg($_GET["host"]));

// ruleid: oss-php-tls-verify-off
curl_setopt($c, CURLOPT_SSL_VERIFYPEER, false);
// ok: oss-php-tls-verify-off
curl_setopt($c, CURLOPT_SSL_VERIFYPEER, true);

// ruleid: oss-php-weak-password-hash
$h = md5($password);
// ok: oss-php-weak-password-hash
$h = password_hash($password, PASSWORD_ARGON2ID);
