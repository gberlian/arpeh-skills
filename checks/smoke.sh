#!/usr/bin/env bash
# Run the examples against pinned packages in a disposable project.
set -euo pipefail
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cp "$(dirname "$0")/smoke.test.tsx" "$dir/"
cd "$dir"
printf '{"private":true}\n' > package.json
printf '{"compilerOptions":{"jsx":"react-jsx","jsxImportSource":"tradjs/client"}}\n' > tsconfig.json
bun add --exact bgrun@4.2.0 tradjs@4.6.5 jsx-ai@0.23.1
mkdir -p app/api/status
cat > app/page.tsx <<'PAGE'
export default function Page() {
  return <main><h1>Hello</h1><div id="counter" /><a href="/api/status">Status</a></main>;
}
PAGE
cat > app/page.client.tsx <<'CLIENT'
import { render } from "tradjs/client";
export default function mount() {
  const root = document.getElementById("counter");
  if (!root) return;
  let count = 0;
  const paint = () => render(<button onClick={() => { count++; paint(); }}>{count}</button>, root);
  paint();
}
CLIENT
cat > app/api/status/route.ts <<'ROUTE'
export function GET() {
  return Response.json({ ok: true });
}
ROUTE
BGRUN_HOME="$dir/bgrun-cli-data" bun run --bun bgrun inline -- bun -e 'console.log("bgrun foreground smoke OK")' | grep -Fx "bgrun foreground smoke OK"
bun test smoke.test.tsx
