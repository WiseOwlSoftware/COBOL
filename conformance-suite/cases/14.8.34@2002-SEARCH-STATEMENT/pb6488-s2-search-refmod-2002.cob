      *>--- conformance-case
      *> id: pb6488-s2-search-refmod-2002
      *> rules: [2002-SR-14.8.34.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2-search-identifier-1-refmod, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.34.2 SR1 - "Identifier-1 shall not be subscripted
      *> or reference modified and its data description entry shall
      *> contain an OCCURS clause including an INDEXED phrase."
      *> Leg: identifier-1 reference modified: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2SEARCHREFMOD2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEF".
          05 ROW OCCURS 2 INDEXED BY OX.
             10 E PIC X OCCURS 3 INDEXED BY IX.
       01 U VALUE "ABC".
          05 NE PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           SET OX TO 2.
           SET IX TO 1.
           SEARCH E(1:1)
               AT END DISPLAY "NOT-FOUND"
               WHEN E(OX, IX) = "E" DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
