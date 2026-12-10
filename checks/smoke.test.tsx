// @jsxImportSource jsx-ai
import { expect, test } from "bun:test";
import { createBgrun } from "bgrun";
import { callLLM } from "jsx-ai";
import { createAppRouter } from "tradjs";

const wait = (ms: number) => new Promise(resolve => setTimeout(resolve, ms));

test.skipIf(process.platform !== "linux")("bgrun starts, reports, captures logs, and stops an isolated service", async () => {
  const manager = createBgrun({ home: `${process.cwd()}/bgrun-data` });
  const name = "test-service";
  await Bun.write("worker.ts", `console.log("skill ready"); setInterval(() => {}, 1000);`);
  await manager.start({ name, cwd: process.cwd(), command: `"${process.execPath}" worker.ts` });
  try {
    expect((await manager.list()).some(process => process.name === name)).toBe(true);
    let logs: unknown;
    for (let i = 0; i < 20; i++) {
      logs = await manager.logs(name, { lines: 30 });
      if (JSON.stringify(logs).includes("skill ready")) break;
      await wait(50);
    }
    expect(JSON.stringify(logs)).toContain("skill ready");
  } finally {
    await manager.stop(name);
    await manager.remove(name);
  }
  expect((await manager.list()).some(process => process.name === name)).toBe(false);
}, 15_000);

test("TradJS serves real JSX and gives the JSON route automatic HEAD and OPTIONS", async () => {
  const router = await createAppRouter({ appDir: `${process.cwd()}/app` });
  const server = Bun.serve({ hostname: "127.0.0.1", port: 0, fetch: router });
  try {
    const html = await (await fetch(server.url)).text();
    expect(html).toContain('<h1>Hello</h1>');
    expect(html).toContain('id="counter"');
    const api = new URL("/api/status", server.url);
    expect(await (await fetch(api)).json()).toEqual({ ok: true });
    const head = await fetch(api, { method: "HEAD" });
    expect(head.status).toBe(200);
    expect(await head.text()).toBe("");
    const options = await fetch(api, { method: "OPTIONS" });
    expect(options.status).toBe(204);
    expect(options.headers.get("allow")).toContain("GET");
  } finally {
    await server.stop(true);
  }
});

test("jsx-ai turns JSX into a provider request and parses the response without an account", async () => {
  const original = globalThis.fetch;
  let request: unknown;
  globalThis.fetch = (async (_url, init) => {
    request = JSON.parse(String(init?.body));
    return Response.json({ choices: [{ message: { content: "A refillable dot-grid notebook." }, finish_reason: "stop" }] });
  }) as typeof fetch;
  try {
    const result = await callLLM(
      <><system>Summarize in one sentence.</system><message role="user">A refillable notebook with dotted pages.</message></>,
      { runtime: "api", provider: "openai", model: "gpt-4o-mini", strategy: "native", apiKey: "test-placeholder", timeoutMs: 1000, retries: 0 },
    );
    expect(request).toMatchObject({ model: "gpt-4o-mini", messages: expect.arrayContaining([
      { role: "system", content: "Summarize in one sentence." },
      { role: "user", content: "A refillable notebook with dotted pages." },
    ]) });
    expect(result.text).toBe("A refillable dot-grid notebook.");
  } finally {
    globalThis.fetch = original;
  }
});
