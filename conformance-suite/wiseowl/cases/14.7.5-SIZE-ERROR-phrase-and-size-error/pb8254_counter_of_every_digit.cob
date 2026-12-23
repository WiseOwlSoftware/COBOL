      *>--- conformance-case
      *> id: pb8254_counter_of_every_digit
      *> rules: [GR-14.7.5-5, DOC-A.1-179]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8254. A counter in a 16-byte binary item takes the
      *> exact sum of its content and the count: INSPECT and UNSTRING
      *> add to T, and PERFORM VARYING moves T from the smallest value
      *> in three steps. The sum in the subscript passes 2 to the power
      *> 127 before the subtraction brings it back to 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8254CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(31) COMP-5.
       01 M PIC S9(31) COMP-5.
       01 T PIC S9(31) COMP-5.
       01 S PIC X(5) VALUE "AABAA".
       01 S1 PIC X(5).
       01 S2 PIC X(5).
       01 K PIC 9(5).
       01 G VALUE "123".
          05 E PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (X) TO X.
           MOVE FUNCTION LOWEST-ALGEBRAIC (M) TO M.
           SUBTRACT 10 FROM X GIVING T.
           INSPECT S TALLYING T FOR ALL "A".
           DISPLAY "INSPECT  " T.
           UNSTRING S DELIMITED BY "B" INTO S1 S2 TALLYING IN T.
           DISPLAY "UNSTRING " T.
           MOVE 0 TO K.
           PERFORM VARYING T FROM M BY 1 UNTIL T > M + 2
             ADD 1 TO K
           END-PERFORM.
           DISPLAY "VARYING  " K.
           DISPLAY "FINAL    " T.
           DISPLAY "ELEMENT  " E (X + 2 - X).
           STOP RUN.
