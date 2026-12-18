      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_5-p1
      *> rules: [2002-GR-8.8.1.3.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.5 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A        PIC 9 VALUE 2.
       01 B        PIC 9 VALUE 3.
       01 R1       PIC V9(31).
       01 R2       PIC 9V99.
       01 E2       PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 ROUNDED = A / B
           DISPLAY R1
           COMPUTE R2 = A / B * 3
           MOVE R2 TO E2
           DISPLAY E2
           STOP RUN.
