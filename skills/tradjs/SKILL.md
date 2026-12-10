---
name: tradjs
description: Build and maintain Bun web applications with TradJS server-rendered JSX, file-based routes, native navigation, and explicit browser rendering without React or hydration.
---

# TradJS

Verified with [`tradjs` 4.6.5](https://www.npmjs.com/package/tradjs/v/4.6.5). Use Bun. Render documents on the server; wire up interactions in client mount files. Native links load new documents, including when the browser animates navigation with View Transitions.

## Start a project

In an existing Bun project, `bun add tradjs@4.6.5`. Set the JSX runtime in `tsconfig.json`:

```json
{
  "compilerOptions": {
    "jsx": "react-jsx",
    "jsxImportSource": "tradjs/client",
    "moduleResolution": "bundler",
    "strict": true
  }
}
```

Place routes under `app/` and run `bunx tradjs serve`. `tradjs build` builds assets; it is not a deployment server or a full HTML export.

`app/page.tsx` renders `/`:

```tsx
export default function Page() {
  return <main><h1>Hello</h1><div id="counter" /><a href="/api/status">Status</a></main>;
}
```

`app/page.client.tsx` mounts behavior for that page:

```tsx
import { render } from "tradjs/client";

export default function mount() {
  const root = document.getElementById("counter");
  if (!root) return;
  let count = 0;
  const paint = () => render(<button onClick={() => { count++; paint(); }}>{count}</button>, root);
  paint();
}
```

`app/api/status/route.ts` handles `/api/status`:

```ts
export function GET() {
  return Response.json({ ok: true });
}
```

## Client rendering

The server HTML is not hydrated. To make something interactive, leave a container in the page and call `render(jsx, container)` from `tradjs/client` in the mount file. There are no hooks: keep state in ordinary variables and call your paint function again after every change.

## Pitfalls

- Changing a variable does not repaint. Call `render` again.
- `render` owns its container: give it an empty element, not server markup you want to keep.
- No `navigate` or `<Link>` exists. Use `<a href>` or `window.location.assign()`. State is lost on navigation; keep it in the URL, storage, cookies or the server.
- No React: no `useState`, `useEffect` or React libraries.
- Client components cannot be async. A server page must be `async` to render an async child.
- Cleanup functions returned by a mount are never called. A mount that hangs delays first paint; a failed one stops those after it.
- Import from `tradjs`, never the former name `melina`.
- Only `page.css` is scoped to a page automatically; `style.css` is not.
- Unsafe URLs, `srcdoc`, event-handler attribute strings and unsafe `style` URLs are dropped when rendering.
- Dynamic server-rendered pages are sent `no-store`. In production `error.tsx` gets a generic message and `error.digest`; find the real error in the server log by that digest.

## Conventions

- `layout.tsx` wraps child pages. The root layout should return a document and render `children`. `layout.client.tsx` runs before page mounts; keep initializers short because they can delay first paint. Mounts are recreated on navigation, and the framework does not invoke returned cleanup functions.
- `app/items/[id]/page.tsx` receives `params`. Async server pages and layouts can await data; client components must be synchronous. Use `notFound()` from `tradjs/server` for a missing resource.
- API route files export named HTTP methods. GET supplies a bodyless HEAD unless you export your own HEAD; automatic OPTIONS and 405 responses advertise allowed methods. For streaming, return a `Response` with a `ReadableStream`, not an async generator.
- `app/globals.css` loads globally; a route's `page.css` is discovered and scoped automatically. Import CSS Modules as `*.module.css`. Use public `tradjs`, `tradjs/server`, `tradjs/web`, and `tradjs/client` imports; do not import server code into client mounts.
- Use `export const ssg = { revalidate: 60 }` only for public pages that can share cached HTML. Add `ssgParams()` for parameterized pages you want prerendered. Enforce authorization server-side in middleware or handlers; do not put user-specific content into public caches.
- Version 4.6.5 aligns SVG/MathML attribute names and namespaces across server and browser rendering. For example, use `<use xlinkHref="#icon" />` for an SVG sprite. For a server-rendered drop shadow filter, prefer `feGaussianBlur` and `feOffset` over `feDropShadow`, which the browser's HTML parser does not adjust to the correct case.

Before handing off, request the actual HTML/API, verify one interaction in a browser when changing mounts, and check the installed `README.md` and `CHANGELOG.md` if working against another release.
