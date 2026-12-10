## Entry 4628 — 2026-12-10 09:27 PST — PB6969: a published class carries its definition only with --repository-definitions on

The copy-of-an-imported-class design's review amendment R1 is decided: carrying a class's source is the publisher's option, off by default; a skeleton still always carries its source. An importer that needs a copy of a class published without one is refused with a diagnostic naming the option. The note is examined and its slice 1 (the behaviour-neutral CarriedDefinition extract) is next.

