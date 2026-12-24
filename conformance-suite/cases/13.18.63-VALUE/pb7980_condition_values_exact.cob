      *>--- conformance-case
      *> id: pb7980_condition_values_exact
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>     2002-SR-13.16.61.2-18, SR-13.18.63.3-27,
      *>     2014-SR-13.18.63.2-22, 2002-SR-13.16.61.2-19,
      *>     SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>     2002-SR-13.16.61.2-28]
      *> accept: {from: 2002}
      *> requires: [A.3-22, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. Values that differ in the 31st digit, and
      *> floating-point ones, are different values, so each entry is
      *> legal: C, D and the content-validation entry of W ascend, and
      *> no FALSE literal is a value of its condition-name. "when
      *> literal-2 is of a class other than alphanumeric or national,
      *> the value of literal-2 shall be less than the value of
      *> literal-3" (§2002:13.16.61.2 SR18 a), §2014:13.18.63.2 SR21
      *> a), §2023:13.18.63.3 SR26 a)). "The value of literal-4 shall
      *> not be equal to the value of any occurrence of literal-2"
      *> (§2002:13.16.61.2 SR19, §2014:13.18.63.2 SR22,
      *> §2023:13.18.63.3 SR27), nor lie in a THROUGH range. "when
      *> literal-6 is of a class other than alphanumeric or national,
      *> the value of literal-5 shall be less than the value of
      *> literal-6" (§2002:13.16.61.2 SR28 a), §2014:13.18.63.2 SR31
      *> a), §2023:13.18.63.3 SR38 a)). X starts as the upper end of
      *> C, so C is true; SET C TO FALSE gives X the literal ending in
      *> 3, for which C is false. Y is 20, between 1.0E1 and 5.0E1;
      *> SET D TO FALSE gives it 60. S is true for the literal ending
      *> in 1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC V9(31) VALUE
             .1234567890123456789012345678902.
          88 C VALUE
             .1234567890123456789012345678901
             THRU .1234567890123456789012345678902
             WHEN SET TO FALSE
             .1234567890123456789012345678903.
       01 Y USAGE FLOAT-LONG VALUE 20.
          88 D VALUE 1.0E1 THRU 5.0E1 WHEN SET TO FALSE 6.0E1.
       01 Z PIC V9(31) VALUE
             .1234567890123456789012345678901.
          88 S VALUE
             .1234567890123456789012345678901
             WHEN SET TO FALSE
             .1234567890123456789012345678902.
       01 W PIC V9(31) VALUE .5.
          88 VALUES
             .1234567890123456789012345678901
             THRU .1234567890123456789012345678902 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C DISPLAY "C TRUE" ELSE DISPLAY "C FALSE" END-IF
           SET C TO FALSE
           IF C DISPLAY "C TRUE" ELSE DISPLAY "C FALSE" END-IF
           IF X = .1234567890123456789012345678903
              DISPLAY "X EXACT" ELSE DISPLAY "X WRONG" END-IF
           IF D DISPLAY "D TRUE" ELSE DISPLAY "D FALSE" END-IF
           SET D TO FALSE
           IF D DISPLAY "D TRUE" ELSE DISPLAY "D FALSE" END-IF
           IF Y = 60 DISPLAY "Y EXACT" ELSE DISPLAY "Y WRONG" END-IF
           IF S DISPLAY "S TRUE" ELSE DISPLAY "S FALSE" END-IF
           SET S TO FALSE
           IF S DISPLAY "S TRUE" ELSE DISPLAY "S FALSE" END-IF
           IF W = .5 DISPLAY "W HALF" ELSE DISPLAY "W WRONG" END-IF
           STOP RUN.
