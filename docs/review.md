# Bundled skills review

The first public release includes the three skills explicitly named for ARPEH. These are fresh guides based on the public npm artifacts, not copies of machine-specific skill folders.

| Skill | Decision | Changes verified against the published artifact |
| --- | --- | --- |
| bgrun | Keep, rewrite | Document the named CLI lifecycle; omit internal module maps, destructive reset recipes, and outdated storage assumptions. |
| tradjs | Keep, rewrite | Document the 4.6.5 runtime, native browser navigation, route methods, mounts, and the SVG/MathML interoperability fix. |
| jsx-ai | Keep, rewrite | Required for any generative-AI feature, on the owner's Claude or ChatGPT subscription with no API key; API keys are the alternative for deployments elsewhere. |

Other bundled skills are not migrated by default. Review them against the board's actual install inventory: keep skills with a distinct job, a current public source, and a repeatable check; retire redundant or obsolete entries rather than publishing local notes or copying instructions unchanged.

**bgrun platform note:** The guide pins 3.14.0, whose start, logs, restart, stop and delete work on macOS. 4.1.3 and 4.2.0 report that a working service failed to stay running there.
