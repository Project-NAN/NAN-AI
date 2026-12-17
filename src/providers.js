import { Ollama } from "ollama";

export const ollama = new Ollama({
    host: process.env.OLLAMA_HOST
});

export async function chat ({model, messages}){
    const response = await ollama.chat({
        model: model ?? process.env.OLLAMA_MODEL,
        messages
    });
    return {
        reply: response.message.content,
        tokens: response.eval_count
    };
}