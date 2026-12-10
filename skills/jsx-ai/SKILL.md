---
name: jsx-ai
description: Build server-side model features with jsx-ai. Use for JSX prompts, structured tool calls, text streaming, or bounded agent loops across provider APIs and the local Codex runtime.
---

# jsx-ai

Verified with [`jsx-ai` 0.23.1](https://www.npmjs.com/package/jsx-ai/v/0.23.1). Install with `bun add jsx-ai@0.23.1`. For prompt files, set `"jsx": "react-jsx"` and `"jsxImportSource": "jsx-ai"` in `tsconfig.json`, or use `// @jsxImportSource jsx-ai` at the top of individual `.tsx` files in projects with a different JSX runtime for the UI.

## Configure the runtime

- For provider APIs, set `JSX_AI_RUNTIME=api`, `JSX_AI_MODEL` to an enabled model ID, and the selected provider's credential (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, or `GEMINI_API_KEY`). Use server-side environment configuration rather than embedding credentials in examples, prompts, logs, or browser code.
- To use a local signed-in Codex session where supported, install `@openai/codex`, run `bunx @openai/codex login`, and set `JSX_AI_RUNTIME=codex`. Codex chooses a model unless overridden. Only use login-based integration when permitted for the account and deployment; see the installed package README for supported configuration. Do not read or copy a local login token in application code.
- Configure a request timeout. For agents, bound the whole run and forward cancellation to long-lived tools. Surface rate-limit errors rather than looping indefinitely.

## Text and structured results

```tsx
// @jsxImportSource jsx-ai
import { callLLM } from "jsx-ai";

const result = await callLLM(
  <>
    <system>Summarize the supplied product in one sentence.</system>
    <message role="user">A refillable notebook with dotted pages.</message>
  </>,
  { timeoutMs: 30_000 },
);
console.log(result.text);
```

Use `callText` for plain message arrays and `streamLLM` for text deltas. To get structured data, declare a `<tool>` with `<param>` children or a JSON Schema `schema` prop. Read `result.toolCalls`, select by name, and validate `args` at runtime before using them. A model may omit a call or produce invalid values; do not parse free-text output as if it were guaranteed JSON.

## Agent loops

Let `runAgent` keep canonical history, tool-call IDs, usage, and stop reasons. Pass initial `history`, a `buildPrompt(history)` function that renders the canonical turns, an allowlisted `executeTool(call, context)` implementation, and `isComplete` if you have a custom completion condition. Preserve message fields such as `toolCalls`, `toolCallId`, `toolName`, `isError`, and `attachments` when projecting history into JSX. Set `maxSteps`, `maxToolCalls`, and `maxDurationMs`. Inspect `result.reason` rather than assuming a returned run completed its work.

Use `onEvent` for one ordered stream of agent text, tool progress, and tool execution events. Partial tool arguments are display data, not instructions to execute. Enforce authorization and validate arguments in the executor even when the tool schema looks precise. Keep tool side effects and application state in the host.

Consult the installed `README.md` for provider selection, `runAgent` options, and usage reporting before adding provider-specific behavior. Exercise a model path against a local fake endpoint for deterministic tests; do a separate opt-in test with an authorized real account if you need to verify live provider behavior.
