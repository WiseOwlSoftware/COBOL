      *>--- conformance-case
      *> id: pb8170_one_character_argument_dynamic_length
      *> rules: [AR-15.70.3-1, AR-15.26.3-2, AR-15.66.3-2,
      *>    2014-AR-15.61.2-2, 2014-AR-15.65.2-1, 2014-AR-15.23.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.5, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB8170 - the argument lengths COBOL-2014 adds to
      *> pb8170_one_character_argument_at_run_time: a DYNAMIC LENGTH
      *> item, whose length is that of the last value stored in it, and
      *> FUNCTION TRIM, whose result can be empty. "Argument-1 shall be
      *> one character position in length" (ORD, §2014:15.65.2 AR1,
      *> §2023:15.70.3 AR1), and so shall argument-2 of DISPLAY-OF
      *> (§2014:15.23.2 AR2, §2023:15.26.3 AR2) and NATIONAL-OF
      *> (§2014:15.61.2 AR2, §2023:15.66.3 AR2). Each other length
      *> sets EC-ARGUMENT-FUNCTION (§2014:15.3 p5, §2023:15.3 AR14).
      *> Each leg runs with a length of 1 (nothing raised), 2 and 0
      *> (RAISED). The empty DYNAMIC LENGTH item received a value of
      *> zero length, the TRIM of an item of spaces. The program
      *> collating sequence is STANDARD-1, ISO/IEC 646, where "a" is
      *> code 97, so ORD of "a" is 98.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8170D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS S1
                                      FOR NATIONAL IS NBA.
       SPECIAL-NAMES.
           ALPHABET S1 FOR ALPHANUMERIC IS STANDARD-1
           ALPHABET NBA FOR NATIONAL IS N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN     PIC N(3) VALUE N"ABC".
       01  A      PIC X(3) VALUE "abc".
       01  SP     PIC X(3) VALUE SPACES.
       01  D0     PIC X DYNAMIC LENGTH LIMIT IS 9.
       01  D1     PIC X DYNAMIC LENGTH LIMIT IS 9.
       01  D2     PIC X DYNAMIC LENGTH LIMIT IS 9.
       01  T0     PIC N(3) VALUE SPACES.
       01  T1     PIC N(3) VALUE N"X  ".
       01  T2     PIC N(3) VALUE N"XY ".
       01  R      PIC X(3).
       01  RN     PIC N(3).
       01  O      PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION TRIM(SP) TO D0.
           MOVE "a" TO D1.
           MOVE "ab" TO D2.
           DISPLAY "ORD DYNAMIC 1".
           IF FUNCTION ORD(D1) = 98 DISPLAY "  98".
           DISPLAY "ORD DYNAMIC 2".
           COMPUTE O = FUNCTION ORD(D2).
           DISPLAY "ORD DYNAMIC 0".
           COMPUTE O = FUNCTION ORD(D0).
           DISPLAY "DISPLAY-OF DYNAMIC 1".
           MOVE FUNCTION DISPLAY-OF(NN D1) TO R.
           DISPLAY "  " R.
           DISPLAY "DISPLAY-OF DYNAMIC 2".
           MOVE FUNCTION DISPLAY-OF(NN D2) TO R.
           DISPLAY "DISPLAY-OF DYNAMIC 0".
           MOVE FUNCTION DISPLAY-OF(NN D0) TO R.
           DISPLAY "NATIONAL-OF TRIM 1".
           MOVE FUNCTION NATIONAL-OF(A FUNCTION TRIM(T1)) TO RN.
           IF RN = N"abc" DISPLAY "  SAME".
           DISPLAY "NATIONAL-OF TRIM 2".
           MOVE FUNCTION NATIONAL-OF(A FUNCTION TRIM(T2)) TO RN.
           DISPLAY "NATIONAL-OF TRIM 0".
           MOVE FUNCTION NATIONAL-OF(A FUNCTION TRIM(T0)) TO RN.
           STOP RUN.
