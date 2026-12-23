      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3_2-p1
      *> rules: [2002-SR-8.3.1.1.3.2-p1, 2014-SR-8.3.1.1.3.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.3.2 p1 (Reserved words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTWRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC IS 9(3) VALUE IS 5.
       01 B PICTURE 9(3) VALUE 5.
       01  A-E PIC ZZ9.
       01  B-E PIC ZZ9.
       PROCEDURE DIVISION.
           IF A IS GREATER THAN 4 THEN
               DISPLAY "GT1"
           END-IF
           IF B GREATER 4
               DISPLAY "GT2"
           END-IF
           IF A IS EQUAL TO B
               DISPLAY "EQ1"
           END-IF
           IF A = B
               DISPLAY "EQ2"
           END-IF
           ADD 10 TO A ON SIZE ERROR
               DISPLAY "ERR1"
           NOT ON SIZE ERROR
               DISPLAY "OK1"
           END-ADD
           ADD 10 TO B SIZE ERROR
               DISPLAY "ERR2"
           NOT SIZE ERROR
               DISPLAY "OK2"
           END-ADD
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
