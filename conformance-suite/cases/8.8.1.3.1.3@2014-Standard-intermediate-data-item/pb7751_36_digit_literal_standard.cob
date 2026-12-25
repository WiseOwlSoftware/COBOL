      *>--- conformance-case
      *> id: pb7751_36_digit_literal_standard
      *> rules: [2014-GR-8.8.1.3.1-1,
      *>     2014-GR-8.8.1.3.1.3.1-1, 2014-GR-8.8.1.3.1.3.1-3,
      *>    2014-GR-8.8.4.1.1.3-p3]
      *> accept: [2014]
      *> requires: [A.3-1, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7751 - under ARITHMETIC IS STANDARD "any operand
      *> of an arithmetic expression that is not already contained in
      *> a standard intermediate data item shall be converted into a
      *> standard intermediate data item" (8.8.1.3.1 item 1), one
      *> that is the whole expression included (its NOTE), "with a
      *> precision of 32 decimal digits" (8.8.1.3.1.1). It is rounded
      *> to 31 digits when it is compared (8.8.1.3.1.3.1 item 1) and
      *> when it is moved to a resultant without ROUNDED (item 3). So
      *> a literal of 36 nines is 2 in COMPUTE and in a relation, and
      *> 1.2345678901234567890123456789012|3456 is stored with 31
      *> digits. A MOVE has no arithmetic expression: every digit is
      *> transferred (14.6.8.1 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7751S.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9.9(30).
       01 E36 PIC +9.9(35)E+9999.
       01 W PIC 9V9(30) VALUE 0.
       01 T2 PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE W = 1.99999999999999999999999999999999999E+0
           MOVE W TO F
           DISPLAY "COMPUTE " F
           COMPUTE E36 = 1.23456789012345678901234567890123456E+0
           DISPLAY "COMPE   " E36
           IF 1.99999999999999999999999999999999999E+0 = T2
             DISPLAY "REL     EQUAL"
           ELSE
             DISPLAY "REL     NOT EQUAL"
           END-IF
           MOVE 1.99999999999999999999999999999999999E+0 TO W
           MOVE W TO F
           DISPLAY "MOVE    " F
           MOVE 1.99999999999999999999999999999999999E-10 TO F
           DISPLAY "MOVE-10 " F
           MOVE 1.23456789012345678901234567890123456E+0 TO E36
           DISPLAY "MOVEE   " E36
           MOVE 1.23456789012345678901234567890123456E-90 TO E36
           DISPLAY "MOVEE-90 " E36
           STOP RUN.
