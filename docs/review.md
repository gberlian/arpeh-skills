# Bundled skills review

The first public release includes the three skills explicitly named for ARPEH. These are fresh guides based on the public npm artifacts, not copies of machine-specific skill folders.

| Skill | Decision | Changes verified against the published artifact |
| --- | --- | --- |
| bgrun | Keep, rewrite | Document the named CLI lifecycle and the Bun SDK with isolated stores; omit internal module maps, destructive reset recipes, and outdated storage assumptions. |
| tradjs | Keep, rewrite | Document the 4.6.5 runtime, native browser navigation, route methods, mounts, and the SVG/MathML interoperability fix. |
| jsx-ai | Keep, rewrite | Use public call and agent APIs with deployment-neutral configuration. Avoid hard-coded model IDs, private credential paths, and assumptions about an owner's account. |

Other bundled skills are not migrated by default. Review them against the board's actual install inventory: keep skills with a distinct job, a current public source, and a repeatable check; retire redundant or obsolete entries rather than publishing local notes or copying instructions unchanged.

**bgrun platform note:** Managed startup failed on macOS with both the preinstalled Bun and 1.4.5. The released ownership check attempts to read Linux-specific process metadata on non-Windows systems. The guide recommends Linux for managed starts and foreground mode on macOS.
