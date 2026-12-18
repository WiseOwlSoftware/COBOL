      *>--- conformance-case
      *> id: 2002-GR-8_5_1_2-p2
      *> rules: [2002-GR-8.5.1.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.2 p2 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELEMREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A    PIC X(3) VALUE "ABC".
           05  B    PIC X(2) VALUE "DE".
           05  C.
               10  D PIC X   VALUE "F".
       01  ELEM     PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY REC
           DISPLAY ELEM
           MOVE "123456" TO REC
           DISPLAY A
           DISPLAY B
           DISPLAY D
           DISPLAY REC
           STOP RUN.
