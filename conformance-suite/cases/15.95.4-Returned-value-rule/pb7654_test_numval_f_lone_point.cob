      *>--- conformance-case
      *> id: pb7654_test_numval_f_lone_point
      *> rules: [RV-15.95.4-1, AR-15.69.3-5, 2014-RV-15.6-T22.82,
      *>    2014-AR-15.64.2-5]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7654 - a space after a decimal point that no digit
      *> precedes, from 2014. §2023:15.69.3 AR5 (§2014:15.64.2 AR5 the
      *> same): "Leading and trailing spaces in argument-1 are ignored.
      *> Embedded spaces in argument-1 are ignored except between the
      *> first numeric digit and the last digit that precedes a letter
      *> 'E'." A space after a lone point comes before the first digit,
      *> so it is ignored; at 2002, whose figure alone admits spaces, it
      *> is the character in error (pb7654_testnumvalf_lone_point_2002).
      *> §2023:15.95.4 RV1 answers 0 for conforming content, the first
      *> character in error, or LENGTH+1. Expected (1-based):
      *>   A " . 5" in X(12)  -> 0, the space is ignored
      *>   B " +." in X(12)   -> 13, the spaces are trailing and the
      *>                         content is incomplete
      *>   C "+ ." in X(12)   -> 13
      *>   D the literal " +." -> 4, LENGTH+1
      *>   E "+ . 5E+1"       -> 0
      *>   F "1. 5"           -> 4, a space between the first digit and
      *>                         the last is not ignored
      *> G NUMVAL-F(" . 5") is 0.50 with no exception; H NUMVAL-F("1.
      *> 5") raises EC-ARGUMENT-FUNCTION (the declarative runs).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7654B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   PIC X(12).
       01 R   PIC 9(3).
       01 R-E PIC ZZ9.
       01 V   PIC 9V99 VALUE 9.99.
       01 V-E PIC 9.99.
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
           MOVE FUNCTION TEST-NUMVAL-F(S) TO R
           MOVE R TO R-E
           DISPLAY "A " R-E
           MOVE " +." TO S
           MOVE FUNCTION TEST-NUMVAL-F(S) TO R
           MOVE R TO R-E
           DISPLAY "B " R-E
           MOVE "+ ." TO S
           MOVE FUNCTION TEST-NUMVAL-F(S) TO R
           MOVE R TO R-E
           DISPLAY "C " R-E
           MOVE FUNCTION TEST-NUMVAL-F(" +.") TO R
           MOVE R TO R-E
           DISPLAY "D " R-E
           MOVE FUNCTION TEST-NUMVAL-F("+ . 5E+1") TO R
           MOVE R TO R-E
           DISPLAY "E " R-E
           MOVE FUNCTION TEST-NUMVAL-F("1. 5") TO R
           MOVE R TO R-E
           DISPLAY "F " R-E
           MOVE " . 5" TO S
           COMPUTE V = FUNCTION NUMVAL-F(S)
           MOVE V TO V-E
           DISPLAY "G " V-E
           MOVE "1. 5" TO S
           DISPLAY "H"
           COMPUTE V = FUNCTION NUMVAL-F(S)
           DISPLAY "AFTER-H"
           STOP RUN.
