import { Router } from "express";
import { chat } from "../providers.js";

const router = Router();
const SYSTEM = 'You are a helpful assistant. Keep answers concise and relevant.';

function buildMessages({ message, history = [] } = {}){

    if(!message) throw new Error("Message is required");

    return [{ role: 'system', content: SYSTEM }, ...history, { role: 'user', content: message }];
}

router.post("/chat", async (req, res) => {

    const started = Date.now();
    const messages = buildMessages(req.body);
    const response = await chat({ ...req.body, messages: messages });
    res.json({ ...response, duration: Date.now() - started });
});

export default router;