      *>--- conformance-case
      *> id: 2002-FMT-8_4_1_2_1
      *> rules: [2002-FMT-8.4.1.2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.1 (Subscripts). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO TBL.
           SET IX TO 2.
           DISPLAY ELT (N + 1).
           DISPLAY ELT (IX + 2).
           DISPLAY ELT (IX - 1).
           STOP RUN.
