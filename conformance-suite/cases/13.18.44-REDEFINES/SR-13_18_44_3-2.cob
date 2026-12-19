      *>--- conformance-case
      *> id: SR-13_18_44_3-2
      *> rules: [SR-13.18.44.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR2 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-REC            PIC X(4) VALUE "ABCD".
       01  B-REC REDEFINES A-REC.
           05  B-1          PIC XX.
           05  B-2          PIC XX.
       01  G-REC.
           05  G-1          PIC X(3) VALUE "XYZ".
           05  G-2 REDEFINES G-1.
               10  G-2A     PIC X.
               10  G-2B     PIC XX.
           05  G-3          PIC X VALUE "Q".
       PROCEDURE DIVISION.
           DISPLAY B-1
           DISPLAY B-2
           DISPLAY G-2A
           DISPLAY G-2B
           DISPLAY G-3
           MOVE "WXYZ" TO A-REC
           DISPLAY B-2
           STOP RUN.
