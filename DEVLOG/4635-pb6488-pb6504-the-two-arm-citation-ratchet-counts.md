## Entry 4635 — 2026-12-10 13:02 PST — PB6488, PB6504: the two-arm citation ratchet counts EditionInfo's calls only; the sweep is cut into seven counted slices

EcRaiseSite's, SpecialNamesBinder's literal rules' and CommunicationBinder's own `Cite` methods were counted as two-arm EditionInfo calls (kb/Work PB6504). They are renamed `Citation` and `DesignatedCitation`, a drift fact refuses any other `Cite` declaration (an interface member included), and `IndexNameRule.AdmitsIndexNameOnly` passes its per-edition text as its 2002 and 2014 arms. The baseline falls from 679 to 662 with no message changed; PB6504 is landed. PB6488 is recut into seven slices, each a landing that lowers the ratchet by its count.

