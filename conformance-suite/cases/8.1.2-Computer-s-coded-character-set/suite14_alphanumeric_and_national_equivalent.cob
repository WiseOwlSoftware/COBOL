      *>--- conformance-case
      *> id: suite14_alphanumeric_and_national_equivalent
      *> rules: [GR-8.1.2-p16, 2014-GR-8.1.1-p16, GR-8.1.3.2-3,
      *>    2002-GR-8.1.2.1-3, 2014-GR-8.1.2.1-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.1.1 p16: the values of the two character sets are
      *> permitted to differ. "However, they shall be treated as
      *> equivalent as required by the applicable rules for
      *> equivalence of alphanumeric and national characters."
      *> §2014:8.8.4.1.1.5 p1 is such a rule: the alphanumeric operand
      *> of a comparison with a national one is treated as if it were
      *> moved to a national item. Letters, digits, the space, and
      *> special characters are each equal to their national
      *> counterparts, and a capital is not equal to a small letter
      *> (§2014:8.1.2.1 GR3 a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EQVAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(12) VALUE "Ab 09 +-*/.$".
       01 N PIC N(12) VALUE N"Ab 09 +-*/.$".
       01 X-CAPITAL PIC X VALUE "A".
       01 N-SMALL PIC N VALUE N"a".
       01 N-MOVED PIC N(12).
       PROCEDURE DIVISION.
       MAIN-P.
           IF X = N DISPLAY "ITEMS EQUAL"
           ELSE DISPLAY "ITEMS NOT EQUAL" END-IF
           IF N = "Ab 09 +-*/.$" DISPLAY "LITERAL EQUAL"
           ELSE DISPLAY "LITERAL NOT EQUAL" END-IF
           MOVE X TO N-MOVED
           IF N-MOVED = N DISPLAY "MOVED EQUAL"
           ELSE DISPLAY "MOVED NOT EQUAL" END-IF
           IF X-CAPITAL = N-SMALL DISPLAY "A EQUAL TO a"
           ELSE DISPLAY "A NOT EQUAL TO a" END-IF
           STOP RUN.
