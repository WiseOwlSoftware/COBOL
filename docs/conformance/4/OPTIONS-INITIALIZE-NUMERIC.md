---
order: 10
---
> ⚖ **DETERMINATION — the OPTIONS INITIALIZE background reaches NUMERIC storage too (§2023:11.9.10 / §2023:14.6.2.3.2
> action 1)**.
> §2023:11.9.10.4 GR5 makes the specified-fill-character a CHARACTER, and §2023:14.6.2.3.2 action 1 sets "the storage
> allocated for the implied or associated sections" to it — with no exception for numeric items; §2023:13.18.63.4
> GR4 c)'s "undefined and set to a value that may or may not be allowed" is the baseline §2023:11.9.10.4 GR6 scopes to
> "If the INITIALIZE clause is not specified". **The realization:** character-formed storage takes the fill
> (alphanumeric, national, numeric-edited, DISPLAY-form boolean, including every such item of an area that a
> REDEFINES clause shares <!-- maintainers: D-B1; the Tier-B backing -->); a fixed-point NUMERIC item without a VALUE clause in a governed section
> takes the fill as its storage <!-- maintainers: image storage, given at bind time --> — USAGE DISPLAY the fill characters, BINARY / COMP-5 / PACKED the fill
> byte in every byte (HIGH-VALUES is the byte 0xFF, A.1 item 31), so `INITIALIZE ALL TO X"5A"` leaves a `PIC 9(4)`
> item holding `ZZZZ` and a `PIC 9(4) COMP` item holding X'5A5A'; a floating-point item takes the value its fill
> bytes encode; a USAGE INDEX item's eight bytes each take the fill byte, a numeric item of usage NATIONAL takes the fill
> like any other, and an OO method's LOCAL-STORAGE is walked under the method's own effective OPTIONS clause; the storage a
> longer level-01 REDEFINES adds to an area (§2023:13.18.44.3 SR8) takes the fill as well. **Two carve-outs, each from a RULE and not from convenience:** class
> object / message-tag / pointer take NULL, because GR4 c) states that as a positive requirement in the same
> sentence; and USAGE BIT starts as zeros in its ceil(n/8) packed bytes, because its storage is
> packed bytes laid out as §2023:8.5.1.6.3 says rather than a run of character positions.
> **Scope:** the clause is COBOL-2023 (Annex E.3.3 item 33), so below 2023 it cannot be written and the
> ordinary start with spaces and zeros remains the conformant realization of §2023:11.9.10.4 GR6's "undefined or specified by
> the implementor" there. **§2023:11.9.10.4 GR3 (the SCREEN arm)** is accepted and stores nothing: a screen item's content is given anew by every
> ACCEPT screen and DISPLAY screen statement, so no rule can observe a content the clause would have initialized
> (D-SCREEN-ITEM-CONTENT, section 3.1). GR1 makes `ALL` imply LOCAL-STORAGE, SCREEN and WORKING-STORAGE. <!-- maintainers: Pinned by `conformance:cases/11.9.10-INITIALIZE/pb152_options_initialize_background`,
> `_sections`, `_local_storage`, `_tier_b`, `_external`, `_figurative` and `_arm_agreement`. -->
