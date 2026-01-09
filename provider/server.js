// JWT風トークン生成（署名なし）
function createMockJwt(payloadObj) {
  const header = Buffer.from(
    JSON.stringify({ alg: "none", typ: "JWT" })
  ).toString("base64url");
  const now = Math.floor(Date.now() / 1000);
  const payload = {
    ...payloadObj,
    iat: now,
    exp: now + 60 * 30, // 30分後
  };
  const payloadStr = Buffer.from(JSON.stringify(payload)).toString("base64url");
  return `${header}.${payloadStr}.`;
}
const http = require("http");

// ログイン可能なユーザーのペアをMapで管理
// ログイン可能なユーザーをMapで管理（email→{id, password}）
const users = new Map([
  ["demo@example.com", { id: "user-1", password: "demo" }],
]);

const server = http.createServer((req, res) => {
  if (req.method === "POST" && req.url === "/login") {
    let body = "";
    req.on("data", (chunk) => {
      body += chunk;
    });
    req.on("end", () => {
      try {
        const data = JSON.parse(body);
        const { email, password } = data;
        const user = users.get(email);
        if (user && user.password === password) {
          const token = createMockJwt({
            sub: user.id,
            email,
          });
          // ログイン成功レスポンス
          res.writeHead(200, { "Content-Type": "application/json" });
          res.end(
            JSON.stringify({
              result: "ok",
              user: { id: user.id, email },
              token,
            })
          );
        } else {
          // ログイン失敗
          res.writeHead(401, { "Content-Type": "application/json" });
          res.end(
            JSON.stringify({
              error: "メールアドレスまたはパスワードが違います",
            })
          );
        }
      } catch (e) {
        res.writeHead(400, { "Content-Type": "application/json" });
        res.end(JSON.stringify({ error: "Invalid JSON" }));
      }
    });
  } else {
    res.writeHead(200, { "Content-Type": "text/plain" });
    res.end("Hello World");
  }
});

const PORT = 3000;
server.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}/`);
});
