      *>--- conformance-case
      *> id: 2002-GR-14_5_9-p1
      *> rules: [2002-GR-14.5.9-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.9 p1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVLAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(3) VALUE "ABC".
          05 B PIC X(3) VALUE "XYZ".
       01 R REDEFINES REC.
          05 R1 PIC X(2).
          05 R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A TO B.
           DISPLAY "[" REC "]".
           MOVE R1 TO R2.
           DISPLAY "[" REC "]".
           STOP RUN.
