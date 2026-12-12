*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6176-redefines-and-own-name-printed-as-written
*> rules: [2002-SR-8.4.1-p1]
*> portable: unverified
*>---
*> kb/Work PB6176 - a diagnostic about a data item names the item, and its REDEFINES target, as the program wrote them.
*>   cite.py --check 8.4.1 "In order to use a resource, a statement shall contain a reference that uniquely identifies that resource"
*>     -> OK §2002:8.4.1
*> RႠ2 REDEFINES NOSUCHႠX: the target names no preceding entry, so the clause is refused. U+10A0 is a letter §2023's case
*> table folds and §2002 Annex D does not (§2002:8.1.2.1 GR4c), so below 2023 the compiler holds the word in a private-use
*> spelling for comparison. The diagnostic names the entry and the target as written: the expected text holds U+10A0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6176RD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RႠ2 REDEFINES NOSUCHႠX PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb6176-undefined-name-printed-as-written
*> rules: [2002-SR-8.4.1-p1]
*> portable: unverified
*>---
*> kb/Work PB6176 - an UNDEFINED name is reported by the word the program wrote.
*>   cite.py --check 8.4.1 "In order to use a resource, a statement shall contain a reference that uniquely identifies that resource"
*>     -> OK §2002:8.4.1
*> ZႠB (the Z, GEORGIAN CAPITAL LETTER AN U+10A0, the B) names no declared item, so the DISPLAY is refused (the item declared is AႠB).
*> U+10A0 is a letter §2023's case table folds and §2002 Annex D does not (§2002:8.1.2.1 GR4c), so below 2023 the
*> compiler holds the word in a private-use spelling for comparison. The diagnostic names the word as written, ZႠB:
*> the expected message text holds U+10A0, and the stand-in would fail the match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6176UW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AႠB PIC X.
       PROCEDURE DIVISION.
           DISPLAY ZႠB
           STOP RUN.
