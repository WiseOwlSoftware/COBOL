## Entry 4814 — 2026-12-15 23:39 PST — PB6886 landed: every edited numeric MOVE, the image-stored receiver and the floating-point group image are emit-tree nodes

The numeric MOVE shapes left on the text path are now nodes of family Move: a PICTURE EDITING phrase's rules as a typed `EditRule[]` (so the edit, the
float edit and both de-edits take them), a LOCALE-edited receiver, a floating-point edited receiver (`FormatFloatStore`, all four value overloads),
alphanumeric and national senders and fills into an edited receiver, a fixed-point receiver stored as its character image, and a floating-point or
unsigned 16-byte sender of a group MOVE. Each probe printed the same run output and the same Roslyn IL before and after. The 1985 and 2002 sign
holder's sender capture needs a var pattern in both printers and moves to PB7244; computed senders belong to the arithmetic families' conversion.
One shape the note listed, a floating-point edited sender with a currency string, has no legal source (§2023:13.18.40.6 Table 10).
