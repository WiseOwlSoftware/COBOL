      *>--- conformance-case
      *> id: 2002-GR-8_8_1_1-6
      *> rules: [2002-GR-8.8.1.1-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.1 GR6 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPRULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-NEG     PIC S9     VALUE -2.
       01 B-ZERO    PIC 9      VALUE 0.
       01 B-SIXTEEN PIC 99     VALUE 16.
       01 R         PIC S9(3)  VALUE 0.
       01 E         PIC -9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED = B-SIXTEEN ** 0.5
           MOVE R TO E
           DISPLAY "A=" E
           COMPUTE R ROUNDED = B-NEG ** 3
           MOVE R TO E
           DISPLAY "B=" E
           COMPUTE R ROUNDED = B-NEG ** 2
           MOVE R TO E
           DISPLAY "C=" E
           COMPUTE R ROUNDED = B-ZERO ** 2
           MOVE R TO E
           DISPLAY "D=" E
           STOP RUN.
