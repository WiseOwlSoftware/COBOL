---
order: 9
---
> ⚖ **DETERMINATION — ALLOCATE's GR8/GR9 fill keys on the OPTIONS INITIALIZE clause's PRESENCE, not its
> section list**. §2023:14.9.3.4 GR8/GR9 say the non-INITIALIZED allocated content
> "depends on the INITIALIZE clause of the OPTIONS paragraph. If it is specified, the content is that of the
> specified-fill-character" — the rules reference the CLAUSE, and allocated storage belongs to no section, so
> the clause's LOCAL-STORAGE/SCREEN/WORKING-STORAGE target list does not scope it: any written INITIALIZE
> clause supplies the fill. No clause → space (GR8's "undefined", the conformant choice). INITIALIZED always
> wins with binary zeros (GR6). A based item's pointers and object references are NULL whatever the fill (GR9); a message tag is of neither class, so it takes the
> fill of a written clause, and is NULL when none is written. <!-- maintainers: Pinned by `conformance:cases/14.9.3-ALLOCATE/pb151_options_fill` and, against the other two consuming arms,
> by `conformance:cases/11.9.10-INITIALIZE/pb152_options_initialize_arm_agreement`. -->
> The specified-fill-character is the one the clause gives the items of the sections it names (§2023:11.9.10.4 GR5 says which character each of its words stands for) <!-- maintainers: resolved once, `InitialStateBackground` over `FigurativeConstants.FillChar`, for all three arms -->; a literal fill is held to §2023:11.9.10.3 SR1's spellings (see the §2023:11.9.10 determination
> below), and HIGH-VALUES is the program collating sequence's highest character (§2023:8.3.3.6.4 GR6), U+FFFF under the native sequence.
