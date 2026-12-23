      *>--- conformance-case
      *> id: pb7905_function_in_range_and_subject
      *> rules: [GR-14.9.13.4-3, GR-14.9.13.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7905 - what a function in an EVALUATE statement does
      *> happens where the statement evaluates it.
      *> 14.9.13.4 GR3: "At the beginning of the execution of the
      *> EVALUATE statement, each selection subject is evaluated and
      *> assigned a value"; GR4 a) 5: a range object is "selection-
      *> subject >= left-part AND selection-subject <= right-part", an
      *> AND whose second condition is not evaluated when the first is
      *> false (8.8.4.13 GR1 and GR2). COBOL-2002: 14.8.12.3 GR3, GR4
      *> and 8.8.4.3 GR1 and GR2, the same words.
      *> The function displays its argument, adds 1 to the external
      *> item N and returns the argument. N is 1 before each leg.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   1 5 >= 6 is false: neither right part is evaluated, and NOT
      *>     of the second range is true.
      *>   2 5 >= 4 is true: the right part is evaluated once.
      *>   3 the subject N is 1 at the beginning, before the function
      *>     of the second subject changes it.
      *>   4 the subject N is 1 although the function in the selection
      *>     object changes it before the comparison.
      *>   5 the function is a subject: evaluated once for two phrases.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7905G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB7905G-X PIC 9 EXTERNAL.
       01 W PIC X.
       LINKAGE SECTION.
       01 V PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING V RETURNING R.
           MOVE V TO W
           DISPLAY "f" W " " WITH NO ADVANCING
           ADD 1 TO PB7905G-X
           MOVE V TO R
           GOBACK.
       END FUNCTION PB7905G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7905EVA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7905G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB7905G-X PIC 9 EXTERNAL.
       01 Y PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO PB7905G-X  DISPLAY "1 " WITH NO ADVANCING
           EVALUATE Y
             WHEN 6 THRU PB7905G(7) DISPLAY "RANGE"
             WHEN NOT 6 THRU PB7905G(8) DISPLAY "NOT-RANGE"
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           MOVE 1 TO PB7905G-X  DISPLAY "2 " WITH NO ADVANCING
           EVALUATE Y
             WHEN 4 THRU PB7905G(7) DISPLAY "RANGE"
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           MOVE 1 TO PB7905G-X  DISPLAY "3 " WITH NO ADVANCING
           EVALUATE PB7905G-X ALSO PB7905G(5)
             WHEN 1 ALSO 5 DISPLAY "N WAS 1"
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           MOVE 1 TO PB7905G-X  DISPLAY "4 " WITH NO ADVANCING
           EVALUATE PB7905G-X
             WHEN PB7905G(1) DISPLAY "N WAS 1"
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           MOVE 1 TO PB7905G-X  DISPLAY "5 " WITH NO ADVANCING
           EVALUATE PB7905G(5)
             WHEN 6 THRU 7 DISPLAY "RANGE"
             WHEN 5 DISPLAY "FIVE"
           END-EVALUATE
           STOP RUN.
       END PROGRAM PB7905EVA.
