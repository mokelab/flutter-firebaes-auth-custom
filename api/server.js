const express = require("express");
const admin = require("firebase-admin");
const app = express();
const port = 3001;

// subとFirebase UIDの対応を保存するmap
const subToFirebaseUidMap = {};

// Firebase Admin SDK 初期化
try {
  var serviceAccount = require("./serviceAccountKey.json");

  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });
} catch (e) {
  console.error("Error initializing Firebase Admin SDK:", e);
}

app.use(express.json());

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.post("/login-with-custom", (req, res) => {
  const { token } = req.body;
  if (!token) {
    return res.status(400).send("token is required");
  }
  // JWTのペイロード部分をデコード
  const payloadBase64 = token.split(".")[1];
  const payload = JSON.parse(
    Buffer.from(payloadBase64, "base64").toString("utf8")
  );
  const sub = payload.sub;
  let firebaseUid = subToFirebaseUidMap[sub];
  if (!firebaseUid) {
    firebaseUid = `myprovider:${sub}`;
    subToFirebaseUidMap[sub] = firebaseUid;
  }
  // Firebase UIDからカスタムトークンを生成
  const customToken = admin
    .auth()
    .createCustomToken(firebaseUid)
    .then((customToken) => {
      res.json({ firebaseUid, customToken });
    })
    .catch((error) => {
      console.error("Error creating custom token:", error);
      res.status(500).send("Failed to create custom token");
    });
});

app.get("/get-linked-account", async (req, res) => {
  // AuthorizationヘッダーからidTokenを取得
  const authHeader = req.headers["authorization"];
  let idToken = null;
  if (authHeader && authHeader.startsWith("Bearer ")) {
    idToken = authHeader.substring(7);
  }
  if (!idToken) {
    return res
      .status(401)
      .json({ error: "idToken is required in Authorization header" });
  }
  try {
    // Firebase Admin SDKでidTokenを検証
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    // Firebase Admin SDKでユーザー情報を取得
    const userRecord = await admin.auth().getUser(decodedToken.uid);
    // providerData配列からproviderIdだけを抽出
    const providerIds = (userRecord.providerData || []).map(
      (pd) => pd.providerId
    );
    // subToFirebaseUidMapから紐付けられたsubを取得
    const linkedSubs = Object.entries(subToFirebaseUidMap)
      .filter(([sub, uid]) => uid === decodedToken.uid)
      .map(([sub, uid]) => sub);
    if (linkedSubs.length !== 0) {
      providerIds.push("myprovider");
    }
    // レスポンスにproviderIdsとlinkedSubsを含める
    res.json({ provider_ids: providerIds });
  } catch (error) {
    // 検証失敗時はエラーを返す
    res.status(401).json({ error: "Invalid idToken", details: error.message });
  }
});

app.post("/link-with-custom", async (req, res) => {
  // AuthorizationヘッダーからidTokenを取得
  const authHeader = req.headers["authorization"];
  let idToken = null;
  if (authHeader && authHeader.startsWith("Bearer ")) {
    idToken = authHeader.substring(7);
  }
  if (!idToken) {
    return res
      .status(401)
      .json({ error: "idToken is required in Authorization header" });
  }
  let firebaseUid;
  let isAnonymous = false;
  try {
    // Firebase Admin SDKでidTokenを検証
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    // 検証成功時はFirebase UIDを取得
    firebaseUid = decodedToken.uid;
    isAnonymous = decodedToken.firebase.sign_in_provider === "anonymous";
  } catch (error) {
    // 検証失敗時はエラーを返す
    return res
      .status(401)
      .json({ error: "Invalid idToken", details: error.message });
  }
  // リクエストボディからカスタムプロバイダーのトークンを取得
  const { token } = req.body;
  if (!token) {
    return res.status(400).send("token is required");
  }
  // JWTのペイロード部分をデコード
  const payloadBase64 = token.split(".")[1];
  const payload = JSON.parse(
    Buffer.from(payloadBase64, "base64").toString("utf8")
  );
  const sub = payload.sub;
  // すでに紐付けられている場合はエラーを返す
  if (subToFirebaseUidMap[sub]) {
    return res.status(400).json({ error: "This account is already linked" });
  }
  // subとFirebase UIDを紐付けて保存
  subToFirebaseUidMap[sub] = firebaseUid;
  // 匿名ユーザーだった場合はカスタムトークンを発行して返す
  if (isAnonymous) {
    const customToken = await admin.auth().createCustomToken(firebaseUid);
    return res
      .status(200)
      .json({ message: "Account linked successfully", customToken });
  }
  res.status(200).json({ message: "Account linked successfully" });
});

app.post("/unlink-from-custom", async (req, res) => {
  // AuthorizationヘッダーからidTokenを取得
  const authHeader = req.headers["authorization"];
  let idToken = null;
  if (authHeader && authHeader.startsWith("Bearer ")) {
    idToken = authHeader.substring(7);
  }
  if (!idToken) {
    return res
      .status(401)
      .json({ error: "idToken is required in Authorization header" });
  }
  // リクエストボディからカスタムプロバイダーのトークンを取得
  const { token } = req.body;
  if (!token) {
    return res.status(400).send("token is required");
  }
  // JWTのペイロード部分をデコード
  const payloadBase64 = token.split(".")[1];
  const payload = JSON.parse(
    Buffer.from(payloadBase64, "base64").toString("utf8")
  );
  const sub = payload.sub;
  // 紐づけが存在しない場合はエラーを返す
  if (!subToFirebaseUidMap[sub]) {
    return res.status(400).json({ error: "This account is not linked" });
  }
  // subとFirebase UIDの紐付けを削除
  delete subToFirebaseUidMap[sub];
  res.status(200).json({ message: "Account unlinked successfully" });
});

app.listen(port, () => {
  console.log(`Server is running on port ${port}`);
});
