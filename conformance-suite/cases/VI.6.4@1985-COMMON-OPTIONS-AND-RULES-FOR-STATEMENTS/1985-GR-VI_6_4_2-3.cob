      *>--- conformance-case
      *> id: 1985-GR-VI_6_4_2-3
      *> rules: [1985-GR-VI.6.4.2-3, 2014-GR-14.7.5-p4,
      *>    1985-GR-VI.6.4.2-p5]
      *> accept: [85, 2014]
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.2 GR3 (COMMON OPTIONS AND RULES FOR STATEMENTS).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 6: "If the ROUNDED phrase is specified, rounding takes place
      *> before checking for size error." Without the phrase 99 + 0.6 is
      *> aligned with the radix point of C, its fraction is truncated,
      *> and 99 does not exceed the largest value of C. Fails if every
      *> result is rounded, or if 99.6 is compared with 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 90.
       01 E PIC 99 VALUE 10.
       01 B PIC 99 USAGE BINARY VALUE 50.
       01 C PIC 99 VALUE 99.
       01 D PIC 99.
       01 G1.
           05 X PIC 99 VALUE 60.
           05 Y PIC 99 VALUE 10.
       01 G2.
           05 X PIC 99 VALUE 50.
           05 Y PIC 99 VALUE 20.
       01  A-E PIC Z9.
       01  E-E PIC Z9.
       01  D-E PIC Z9.
       01  C-E PIC Z9.
       01  X-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       PROCEDURE DIVISION.
       P1.
           ADD 20 TO A E
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 1"
               NOT ON SIZE ERROR
               DISPLAY "NO SIZE ERROR 1"
           END-ADD.
           MOVE A TO A-E
           DISPLAY A-E.
           MOVE E TO E-E
           DISPLAY E-E.
           ADD 60 TO B
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 2"
           END-ADD.
           MOVE B TO D.
           MOVE D TO D-E
           DISPLAY D-E.
           ADD 0.6 TO C ROUNDED
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 3"
           END-ADD.
           MOVE C TO C-E
           DISPLAY C-E.
           ADD 1 TO D
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 4"
               NOT ON SIZE ERROR
               DISPLAY "NO SIZE ERROR 4"
           END-ADD.
           MOVE D TO D-E
           DISPLAY D-E.
           ADD CORRESPONDING G1 TO G2
               ON SIZE ERROR
                   MOVE X OF G2 TO X-E1
                   MOVE Y OF G2 TO Y-E1
                   DISPLAY "SIZE ERROR 5 " X-E1 " " Y-E1
           END-ADD.
           MOVE 99 TO C.
           ADD 0.6 TO C
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 6"
               NOT ON SIZE ERROR
               DISPLAY "NO SIZE ERROR 6"
           END-ADD.
           MOVE C TO C-E.
           DISPLAY C-E.
           STOP RUN.
