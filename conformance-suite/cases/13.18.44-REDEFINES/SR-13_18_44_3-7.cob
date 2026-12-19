      *>--- conformance-case
      *> id: SR-13_18_44_3-7
      *> rules: [SR-13.18.44.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR7 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFMUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A       PIC X(4) VALUE "WXYZ".
           05  B REDEFINES A.
               10  B1  PIC X(2).
               10  B2  PIC X(2).
           05  C REDEFINES A.
               10  C1  PIC X.
               10  C2  PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY B2
           DISPLAY C2
           MOVE "QR" TO B1
           DISPLAY A
           DISPLAY C1
           STOP RUN.
