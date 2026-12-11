      *>--- conformance-case
      *> id: pb6488-s2-inspect-tally-2002
      *> rules: [SR-14.9.22.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of pb1127-inspect-index-item-tally-counter, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB1127 - ISO 14.9.22.3 SR5 (cite.py --check 14.9.22.3 "Identifier-2 shall reference an elementary numeric data item" -> OK 5):
      *> a USAGE INDEX item is class INDEX, never numeric (8.5.2.1 Table 2), so it is not an INSPECT TALLYING
      *> counter; its storage PICTURE (category numeric, zero digits) used to pass the screen and the tally
      *> was then stored through a zero-digit profile. Expected: COBOL0847 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2INSPECTTALLY2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N USAGE INDEX.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR ALL "A"
           STOP RUN.
