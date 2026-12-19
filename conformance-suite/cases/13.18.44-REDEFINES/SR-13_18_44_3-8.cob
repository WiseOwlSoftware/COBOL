      *>--- conformance-case
      *> id: SR-13_18_44_3-8
      *> rules: [SR-13.18.44.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR8 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-SHORT        PIC X(4).
       01  B-LONG REDEFINES A-SHORT PIC X(8).
       01  LEN            PIC 99.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABCDEFGH" TO B-LONG
           DISPLAY A-SHORT
           MOVE "WXYZ" TO A-SHORT
           DISPLAY B-LONG(1:4)
           MOVE FUNCTION LENGTH(B-LONG) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
