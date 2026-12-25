      *>--- conformance-case
      *> id: 2002-GR-8_8_1_1-6
      *> rules: [2002-GR-8.8.1.1-6, 2014-GR-8.8.1.1-6, GR-8.8.1.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.1 GR6 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-NEG     PIC S9     VALUE -8.
       01 B-ZERO    PIC 9      VALUE 0.
       01 B-SIXTEEN PIC 99     VALUE 16.
       01 X-ZERO    PIC 9      VALUE 0.
       01 X-NEG     PIC S9     VALUE -1.
       01 R         PIC S9(3)  VALUE 7.
       01 E         PIC -9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED = B-ZERO ** X-ZERO
               ON SIZE ERROR DISPLAY "A1 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "A1 NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E DISPLAY "A1 R=" E
           MOVE 7 TO R
           COMPUTE R ROUNDED = B-ZERO ** X-NEG
               ON SIZE ERROR DISPLAY "A2 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "A2 NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E DISPLAY "A2 R=" E
           MOVE 7 TO R
           COMPUTE R ROUNDED = B-SIXTEEN ** 0.5
               ON SIZE ERROR DISPLAY "B SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "B NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E DISPLAY "B R=" E
           MOVE 7 TO R
           COMPUTE R ROUNDED = B-NEG ** 0.5
               ON SIZE ERROR DISPLAY "C1 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "C1 NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E DISPLAY "C1 R=" E
           MOVE 7 TO R
           COMPUTE R ROUNDED = B-NEG ** (1 / 3)
               ON SIZE ERROR DISPLAY "C2 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "C2 NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E DISPLAY "C2 R=" E
           MOVE 7 TO R
           COMPUTE R ROUNDED = B-NEG ** 2
               ON SIZE ERROR DISPLAY "C3 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "C3 NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E DISPLAY "C3 R=" E
      *> Rule 6 a) needs an exponent greater than zero for a base of
      *> zero, and 2 is one: no size error, and 0 ** 2 is 0.
           MOVE 7 TO R
           COMPUTE R ROUNDED = B-ZERO ** 2
               ON SIZE ERROR DISPLAY "A3 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "A3 NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO E DISPLAY "A3 R=" E
           STOP RUN.
