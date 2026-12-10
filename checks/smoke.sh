#!/usr/bin/env bash
# Run the examples against pinned packages in a disposable project.
set -euo pipefail
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cp "$(dirname "$0")/smoke.test.tsx" "$dir/"
cd "$dir"
printf '{"private":true}\n' > package.json
printf '{"compilerOptions":{"jsx":"react-jsx","jsxImportSource":"tradjs/client"}}\n' > tsconfig.json
bun add --exact bgrun@3.14.0 tradjs@4.6.5 jsx-ai@0.23.1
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
# bgrun: a full service lifecycle in a throwaway home, so real services are untouched.
mkdir -p bgrun-home
echo 'console.log("skill ready"); setInterval(() => {}, 1000)' > worker.ts
b() { env -u BGRUN_DB HOME="$dir/bgrun-home" bun "$dir/node_modules/bgrun/dist/index.js" "$@"; }
name=skill-smoke-$$
trap 'b --delete "$name" >/dev/null 2>&1 || true; rm -rf "$dir"' EXIT
b --name "$name" --directory "$dir" --command 'bun run worker.ts' >/dev/null
sleep 2
b --json | grep -q '"running"'
b "$name" --logs --lines 5 | grep -q 'skill ready'
b --restart "$name" >/dev/null
sleep 2
b --json | grep -q '"running"'
b --stop "$name" >/dev/null
b --delete "$name" >/dev/null
if b --json | grep -q "$name"; then echo "bgrun did not delete the service"; exit 1; fi
echo "bgrun lifecycle OK"
bun test smoke.test.tsx
