      *>--- conformance-case
      *> id: 2002-GR-14_8_25_3-4
      *> rules: [2002-GR-14.8.25.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.25.3 GR4 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9V9 VALUE 2.5.
       01  B        PIC 9V9 VALUE 1.5.
       01  R1       PIC 99  VALUE 0.
       01  R2       PIC 99  VALUE 0.
       01  C        PIC 9   VALUE 5.
       01  R1-E PIC Z9.
       01  R2-E PIC Z9.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY A BY B GIVING R1 ROUNDED
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MULTIPLY A BY B GIVING R2
           MOVE R2 TO R2-E
           DISPLAY R2-E
           MULTIPLY 3 BY C
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-MULTIPLY
           MOVE C TO C-E
           DISPLAY C-E
           STOP RUN.
