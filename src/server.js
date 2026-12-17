import express from "express";
import chatRouter from "./routes/chat.js";

const app = express();
app.use(express.json({ limit: "1mb" }));
app.use(express.static("public"));

app.get("/health", (req, res) => {
  res.json({ ok: true});
});
app.use("/api", chatRouter);

const port = process.env.PORT ?? 3000;
app.listen(port, (err) => {
  if (err) {
    console.error("Failed to start server:", err);
    process.exit(1);
  }
  console.log(`Server is running on port ${port}`);
});