      *>--- conformance-case
      *> id: 2002-GR-13_9_3-5
      *> rules: [2002-GR-13.9.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.3 GR5 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLCONST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 N PIC 9(2).
          05 T PIC X(3) OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 C CONSTANT AS BYTE-LENGTH OF REC.
       01 D PIC 99.
       01 E PIC 99.
       01  D-E PIC Z9.
       01  E-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 1 TO N
           MOVE C TO D
           MOVE D TO D-E
           DISPLAY D-E
           COMPUTE E = C + 1
           MOVE E TO E-E
           DISPLAY E-E
           STOP RUN.
