      *>--- conformance-case
      *> id: GR-13_18_49_4-2
      *> rules: [GR-13.18.49.4-2, 2014-GR-13.18.49.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.4 GR2 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 A PIC X(3).
          05 B.
             10 C PIC 9(2).
       01 WRAP.
          05 TGT SAME AS SRC.
          05 TAIL PIC X.
       01 LEN PIC 9(2).
       01  C-E1 PIC Z9.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO A OF SRC
           MOVE 12 TO C OF B OF SRC
           MOVE "XYZ" TO A OF TGT
           MOVE 34 TO C OF B OF TGT
           MOVE "*" TO TAIL
           DISPLAY A OF TGT
           MOVE C OF B OF TGT TO C-E1
           DISPLAY C-E1
           DISPLAY B OF TGT
           DISPLAY WRAP
           DISPLAY SRC
           MOVE FUNCTION LENGTH(TGT) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
