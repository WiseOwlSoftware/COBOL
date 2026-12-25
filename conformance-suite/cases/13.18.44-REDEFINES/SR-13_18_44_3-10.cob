      *>--- conformance-case
      *> id: SR-13_18_44_3-10
      *> rules: [SR-13.18.44.3-10, 2014-GR-13.18.44.3-2,
      *>    2014-SR-13.18.44.2-10, GR-13.18.44.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR10 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GROUP.
           05 A-AREA PIC X(4).
           05 B-NUM REDEFINES A-AREA PIC 9(4).
           05 C-PARTS REDEFINES A-AREA.
               10 C-1 PIC XX.
               10 C-2 PIC XX.
           05 D-NEXT PIC X(2).
       01  B-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE "1234" TO A-AREA
           MOVE "ZZ" TO D-NEXT
           MOVE B-NUM TO B-NUM-E
           DISPLAY B-NUM-E
           DISPLAY C-2
           DISPLAY C-1
           DISPLAY WS-GROUP
           STOP RUN.
