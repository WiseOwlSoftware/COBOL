---
order: 18
---
> ⚖ **DETERMINATION — a WRITE without the ADVANCING phrase is an explicit `AFTER ADVANCING 1 LINE` in every state
> of the device, and a file supports vertical positioning when its description carries a LINAGE clause or the program
> names an ADVANCING phrase on any WRITE of it**. §2023:14.9.51.4 GR25: "If the ADVANCING phrase is not used, automatic advancing shall be provided by the
> implementor to act as if the user has specified AFTER ADVANCING 1 LINE". The
> standard names no implementor choice of PLACEMENT, so the two spellings do the same thing <!-- maintainers: `SequentialConnector.WriteRecord`
> reroutes the omitted phrase to `WriteAdvancingRecord(lines: 1, before: false)` -->, whatever the device holds: after a
> BEFORE write, whose own advance already ended the line, a plain WRITE advances AGAIN (one empty line, as AFTER
> does); on a LINAGE page the first plain WRITE after OPEN presents on body line 2 (§2023:13.18.34.4 GR7d puts the
> counter at 1, and the AFTER advance makes it 2, GR7 c) 3), and an overflowing plain WRITE presents ON line 1 of the
> next page (GR26 a) with the AFTER phrase implied); a line sequential file does not travel twice around an AFTER
> write. The omitted phrase never takes BEFORE's placement, so none of those is a line off the file the spelled-out
> phrase writes. <!-- maintainers: Pinned by `PlainWriteAdvancingConformanceTests` (every
> three-write mix of plain, AFTER and BEFORE over record sequential and line sequential files, with and without
> LINAGE, written both ways and compared byte for byte) and by `conformance:cases/14.9.51-WRITE/pb1027_plain_write_is_after_advancing_85` and
> `conformance:cases/14.9.51-WRITE/pb1027_plain_write_is_after_advancing`. -->
> **The latitude.** GR25's own first
> sentences — "If the physical file does not support vertical positioning, the ADVANCING and END-OF-PAGE phrases are
> ignored" — leave to the implementor which physical files support it (Annex A.3 item 37 is claimed in §2, but the
> claim is that the PHRASES work; a text file on disk that no program ever asked to position is not a device that
> has a page). Wise Owl COBOL's determination: a file supports vertical positioning when (a) its description has a
> LINAGE clause (positioned from OPEN: GR7 d), or (b) any WRITE of it in the program names an ADVANCING phrase
> <!-- maintainers: `FileModel.WrittenWithAdvancing`, told to the connector at registration as `AdvancingDeclared` --> (a report file reaches
> the medium only through such a WRITE), or (c) an ADVANCING phrase has been written to it since the OPEN
> (the EXTERNAL file another program positions) <!-- maintainers: `SequentialConnector.SupportsVerticalPositioning` -->.
> A file for which none holds — an ordinary text file or fixed-block data file written with plain WRITEs only —
> has nothing to position, so its plain WRITE is the record and its own line end (a line sequential delimiter, or
> nothing for a record sequential block): NO leading empty line, the shape GnuCOBOL 3.2 writes by default. Reading
> every sequential file as positioned would give such a file a leading empty line, as GnuCOBOL's `-fwrite-after` does; that flag is NOT the default (default `cobc` writes `AAAAA` LF `BBBBB` LF for two
> plain WRITEs and treats a plain WRITE as a BEFORE write on every file), so following GnuCOBOL where ISO leaves
> the choice does not select it. **The capability is a property of the program, decided at compile time**
> (a capability read from the run's
> history would put a plain WRITE that precedes a file's first ADVANCING write on a line of its own, where §1985:VII.4.7.4
> GR16 and §2023:14.9.51.4 GR25 make it AFTER ADVANCING 1 LINE whichever WRITE of the file runs first): a plain `A`
> followed by `AFTER ADVANCING 1 LINE` `B` is LF `A` LF `B` LF, the file the all-spelled-out program writes.
> <!-- maintainers: `1985-GR-VII_4_7_4-16-plain-first` --> An EXTERNAL file shared by programs is a print file when ANY describing program writes an ADVANCING phrase to
> it <!-- maintainers: `FileRegistration.Register` ORs the declaration into the one connector -->, and one whose describing programs are activated after its
> first plain WRITE has run still gets the capability at run time from the first ADVANCING write <!-- maintainers: `_printControl` -->. **A describer compiled APART is consulted from its activation, not before**: (b) is a fact of the COMPILATION GROUP the compiler reads, shared by every program of the group that describes the file <!-- maintainers: `ExternalFileConnectorRules.ShareAdvancing` -->, and a separately compiled program is reached only when a CALL activates it, so an EXTERNAL file whose only ADVANCING describer is compiled apart is not a print file until that describer has been activated or its ADVANCING write has run, and the opener's earlier plain WRITEs are bare records. Which files support vertical positioning is the implementor's (above), and a program compiled apart is found at its CALL: nothing the run unit holds when the file is opened names it. <!-- maintainers: Pinned by `conformance:wiseowl/cases/VII.4.7@1985-WRITE-STATEMENT/pb5766_external_advancing_separate_unit` (P1 and P2 bare, A2 after two line feeds, P3 after one). -->
