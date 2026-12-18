      *>--- conformance-case
      *> id: 2002-SR-8_5_1_2_1-p1
      *> rules: [2002-SR-8.5.1.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.2.1 p1 (Levels). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  GRP-1.
               49  F1     PIC X(2) VALUE "AB".
               49  F2     PIC X(2) VALUE "CD".
           05  F3         PIC X    VALUE "E".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY REC
           DISPLAY GRP-1
           DISPLAY F2
           DISPLAY F3
           STOP RUN.
