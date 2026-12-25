      *>--- conformance-case
      *> id: pb7654_test_numval_lone_point
      *> rules: [RV-15.93.4-1, AR-15.67.3-2,
      *>    2014-AR-15.62.2-2, 2014-AR-15.62.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7654 (the NUMVAL sibling) - a space after a decimal
      *> point that no digit precedes, from 2014. §2023:15.67.3 AR2
      *> (§2014:15.62.2 AR2 the same): "Leading and trailing spaces in
      *> argument-1 are ignored. Embedded spaces in argument-1 are
      *> ignored only if they appear before the first digit." The space
      *> after a lone point is before the first digit, so it is ignored;
      *> at 2002 it is the character in error
      *> (pb7654_testnumval_lone_point_2002). §2023:15.93.4 RV1.
      *> Expected:
      *>   A " . 5" in X(12)  -> 0
      *>   B "- . 5" in X(12) -> 0
      *>   C " +." in X(12)   -> 13, the spaces are trailing and the
      *>                         content is incomplete
      *>   D "1. 5"           -> 4, a space after the first digit is not
      *>                         ignored
      *> E NUMVAL("- . 5") is -0.50 with no exception; F NUMVAL("1. 5")
      *> raises EC-ARGUMENT-FUNCTION (the declarative runs).
      *> TEST-NUMVAL-C has no embedded-space rule (§2023:15.68.3 AR4e):
      *> G TEST-NUMVAL-C(" . 5") -> 3.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7654D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   PIC X(12).
       01 R   PIC 9(3).
       01 R-E PIC ZZ9.
       01 V   PIC S9V99 VALUE 9.99.
       01 V-E PIC -9.99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-P.
           DISPLAY "ARG-ERROR".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE " . 5" TO S
           MOVE FUNCTION TEST-NUMVAL(S) TO R
           MOVE R TO R-E
           DISPLAY "A " R-E
           MOVE "- . 5" TO S
           MOVE FUNCTION TEST-NUMVAL(S) TO R
           MOVE R TO R-E
           DISPLAY "B " R-E
           MOVE " +." TO S
           MOVE FUNCTION TEST-NUMVAL(S) TO R
           MOVE R TO R-E
           DISPLAY "C " R-E
           MOVE FUNCTION TEST-NUMVAL("1. 5") TO R
           MOVE R TO R-E
           DISPLAY "D " R-E
           MOVE "- . 5" TO S
           COMPUTE V = FUNCTION NUMVAL(S)
           MOVE V TO V-E
           DISPLAY "E " V-E
           MOVE "1. 5" TO S
           DISPLAY "F"
           COMPUTE V = FUNCTION NUMVAL(S)
           DISPLAY "AFTER-F"
           MOVE " . 5" TO S
           MOVE FUNCTION TEST-NUMVAL-C(S) TO R
           MOVE R TO R-E
           DISPLAY "G " R-E
           STOP RUN.
