## Entry 4131 — 2026-11-28 22:23 PST — Notes: level-number CA1806 lead filed beside PB6392, DataBinder.cs semgrep lead filed beside PB5977

A report from the PB6280 branch carried two note-ready defects. The first, a discarded `int.TryParse(levelNumber().GetText())` result at six binder sites plus the same parse written as expressions at nine more, is the mechanism PB6392 already files (one reader of the level number), so it is a follow-up file beside PB6392 and no new id was used. The second, `DataBinder.cs` unreadable to semgrep and unnamed in `WHOLE_FILE_UNREADABLE`, is PB5977's mechanism and is a follow-up file beside it. No code changed.

