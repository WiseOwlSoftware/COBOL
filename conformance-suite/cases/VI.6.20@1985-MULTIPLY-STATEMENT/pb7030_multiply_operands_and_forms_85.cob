      *>--- conformance-case
      *> id: pb7030_multiply_operands_and_forms_85
      *> rules: [1985-SR-VI.6.20.3-1, 1985-SR-VI.6.20.3-2,
      *>     1985-SR-VI.6.20.3-3, 1985-FMT-VI.6.20.2,
      *>    2014-FMT-14.9.25.1, 2002-FMT-14.8.25.1, FMT-14.9.26.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.20.3 SR1 - each identifier is a numeric elementary
      *> item, and in format 2 each one after GIVING is a numeric or a
      *> numeric edited elementary item. SR2 - each literal is a numeric
      *> literal. L1: MULTIPLY 6 BY A (A 7) stores 42. L2: MULTIPLY A BY
      *> 2 GIVING ED N stores 84 in the edited ED (" 84") and in the
      *> numeric N (84).
      *> SR3 - the composite of the receiving items, aligned on the
      *> decimal point, is at most 18 digits. L3: P (9(10)V9(8)) and Q
      *> (9(6)V9(4)) superimpose to 10 integer and 8 fraction digits,
      *> exactly 18; 1.5 * 3 is 4.5 in both. L4: an 18 digit receiver,
      *> 3 * 333333333333333333 is 999999999999999999.
      *> §1985:VI.6.20.2 - the word ON of ON SIZE ERROR and of NOT ON
      *> SIZE ERROR is optional in both formats. S is PIC 9 holding 5.
      *> Format 1: 9 * 5 is a size error with ON (F1A) and without (F1B)
      *> and S stays 5; 1 * 5 is not (F1C, F1D). Format 2: S * 9 GIVING T
      *> is a size error (F2A, F2B, T stays 0); S * 1 is not (F2C, F2D,
      *> T 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030M1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 7.
       01  ED PIC ZZ9.
       01  N PIC 99.
       01  NE PIC ZZ9.
       01  P PIC 9(10)V9(8).
       01  Q PIC 9(6)V9(4).
       01  PE PIC 9(10).9(8).
       01  QE PIC 9(6).9(4).
       01  N18 PIC 9(18) VALUE 333333333333333333.
       01  XA PIC X(18).
       01  S PIC 9 VALUE 5.
       01  T PIC 9 VALUE 0.
       01  SA PIC X.
       01  TA PIC X.
       PROCEDURE DIVISION.
       P1.
           MULTIPLY 6 BY A.
           MOVE A TO NE
           DISPLAY "L1 " NE.
           MULTIPLY A BY 2 GIVING ED N.
           MOVE N TO NE
           DISPLAY "L2 " ED " " NE.
           MULTIPLY 1.5 BY 3 GIVING P Q.
           MOVE P TO PE
           MOVE Q TO QE
           DISPLAY "L3 " PE " " QE.
           MULTIPLY 3 BY N18.
           MOVE N18 TO XA
           DISPLAY "L4 " XA.
           MULTIPLY 9 BY S
               ON SIZE ERROR DISPLAY "F1A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1A OK"
           END-MULTIPLY.
           MULTIPLY 9 BY S
               SIZE ERROR DISPLAY "F1B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1B OK"
           END-MULTIPLY.
           MULTIPLY 1 BY S
               ON SIZE ERROR DISPLAY "F1C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1C OK"
           END-MULTIPLY.
           MULTIPLY 1 BY S
               SIZE ERROR DISPLAY "F1D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1D OK"
           END-MULTIPLY.
           MOVE S TO SA
           DISPLAY "S " SA.
           MULTIPLY S BY 9 GIVING T
               ON SIZE ERROR DISPLAY "F2A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2A OK"
           END-MULTIPLY.
           MULTIPLY S BY 9 GIVING T
               SIZE ERROR DISPLAY "F2B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2B OK"
           END-MULTIPLY.
           MOVE T TO TA
           DISPLAY "T " TA.
           MULTIPLY S BY 1 GIVING T
               ON SIZE ERROR DISPLAY "F2C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2C OK"
           END-MULTIPLY.
           MULTIPLY S BY 1 GIVING T
               SIZE ERROR DISPLAY "F2D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2D OK"
           END-MULTIPLY.
           MOVE T TO TA
           DISPLAY "T " TA.
           STOP RUN.
