// Bilerek hatali ornekler: yalnizca kurallari denemek icin. Derlemeyin.
class Ornek {
    void sql(Statement st, Connection con, String id) throws Exception {
        // ruleid: oss-java-sql-injection
        st.executeQuery("SELECT * FROM users WHERE id = " + id);
        // ok: oss-java-sql-injection
        con.prepareStatement("SELECT * FROM users WHERE id = ?");
    }

    void cmd(String host) throws Exception {
        // ruleid: oss-java-command-injection
        Runtime.getRuntime().exec("ping " + host);
        // ok: oss-java-command-injection
        new ProcessBuilder("ping", host).start();
    }

    void csrf(HttpSecurity http) throws Exception {
        // ruleid: oss-java-csrf-off
        http.csrf(c -> c.disable());
        // ok: oss-java-csrf-off
        http.csrf(c -> c.spa());
    }

    void cookie(Cookie c) {
        // ruleid: oss-java-insecure-cookie
        c.setHttpOnly(false);
        // ok: oss-java-insecure-cookie
        c.setHttpOnly(true);
    }
}
