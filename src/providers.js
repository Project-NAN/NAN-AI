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

export async function* chatStream({ model, messages, signal }){
    const stream = await ollama.chat({
        model: model ?? process.env.OLLAMA_MODEL,
        messages,
        stream: true
    });
    signal?.addEventListener("abort", () => {
        stream.abort();
    });
    for await (const part of stream) {
        yield part.message.content;
    }
}