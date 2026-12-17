import { Router } from "express";
import { chat, chatStream } from "../providers.js";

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

router.post("/chat/stream", async (req, res) => {
    const started = Date.now();
    const messages = buildMessages(req.body);
    const controller = new AbortController();
    res.on("close", () => {
        controller.abort();
    }); //client left: stop the model

    res.set( { "Content-Type": "text/event-stream" , "Cache-Control": "no-cache" } );
    res.flushHeaders();

    try{
        for await (const text of chatStream({ ...req.body, messages, signal: controller.signal })) {
            res.write(`data: ${JSON.stringify({text})}\n\n`);
        }
        res.write(`data: [DONE]\n\n`);
    } catch (err) {
        if(!controller.signal.aborted) {
            res.write(`data: ${JSON.stringify({error: err.message})}\n\n`);
        }
    }
    res.end();
});

export default router;