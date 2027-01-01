// Bilerek hatali ornekler: yalnizca kurallari denemek icin. Derlemeyin.
class Ornek : Controller
{
    void Sql(SqlConnection con, string id)
    {
        // ruleid: oss-csharp-sql-injection
        var a = new SqlCommand("SELECT * FROM U WHERE Id = " + id, con);
        // ruleid: oss-csharp-sql-injection
        var b = new SqlCommand($"SELECT * FROM U WHERE Id = {id}", con);
        // ok: oss-csharp-sql-injection
        var c = new SqlCommand("SELECT * FROM U WHERE Id = @id", con);
    }

    void Xss(string value)
    {
        // ruleid: oss-csharp-xss
        var a = Html.Raw(value);
        // ok: oss-csharp-xss
        var b = Html.Encode(value);
    }

    void Tls(HttpClientHandler h)
    {
        // ruleid: oss-csharp-tls-verify-off
        h.ServerCertificateCustomValidationCallback = (a, b, c, d) => true;
        // ok: oss-csharp-tls-verify-off
        h.CheckCertificateRevocationList = true;
    }

    // ruleid: oss-csharp-csrf-off
    [IgnoreAntiforgeryToken]
    public void Pay() { }

    // ok: oss-csharp-csrf-off
    [ValidateAntiForgeryToken]
    public void PaySafe() { }

    void Cookies()
    {
        // ruleid: oss-csharp-insecure-cookie
        var a = new CookieOptions { HttpOnly = false };
        // ok: oss-csharp-insecure-cookie
        var b = new CookieOptions { HttpOnly = true, Secure = true };
    }
}
