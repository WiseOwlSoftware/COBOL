      *>--- conformance-case
      *> id: pb7654_testnumval_lone_point_2002
      *> rules: [2002-RV-15.75.3-1, 2002-AR-15.54.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7654 (the NUMVAL sibling) - a space after a decimal
      *> point that no digit precedes. §2002:15.54.2 AR1's figure gives
      *> the significand as "digit [ . [ digit ] ]" or ". digit", its
      *> space-strings standing around the sign and after the whole
      *> significand, and 2002 has no rule that ignores other embedded
      *> spaces (that is §2014:15.62.2 AR2, from 2014). So the space is
      *> the first character in error (§2002:15.75.3 RV1b). Expected:
      *>   A " . 5" in X(12)  -> 3
      *>   B "- . 5" in X(12) -> 4
      *>   C " .5 -"          -> 0 (the control conforms)
      *> D NUMVAL(" . 5") raises EC-ARGUMENT-FUNCTION (§2002:15.2; the
      *> declarative runs); E NUMVAL(" .5 -") is -0.50.
      *> F NUMVAL("-12-") raises it too: the sign stands before the
      *> digits in the one format and after them in the other, in none
      *> on both sides.
      *> Z the argument G has no element, so it is zero-length, which
      *> NOTE 3 of §2002:15.75.3 RV1 names: LENGTH + 1, that is 1.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7654C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   PIC X(12).
       01 R   PIC 9(3).
       01 R-E PIC ZZ9.
       01 V   PIC S9V99 VALUE 9.99.
       01 V-E PIC -9.99.
       01 N   PIC 9 VALUE 0.
       01 G.
          05 C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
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
           MOVE FUNCTION TEST-NUMVAL(" .5 -") TO R
           MOVE R TO R-E
           DISPLAY "C " R-E
           MOVE " . 5" TO S
           DISPLAY "D"
           COMPUTE V = FUNCTION NUMVAL(S)
           DISPLAY "AFTER-D"
           COMPUTE V = FUNCTION NUMVAL(" .5 -")
           MOVE V TO V-E
           DISPLAY "E " V-E
           MOVE "-12-" TO S
           DISPLAY "F"
           COMPUTE V = FUNCTION NUMVAL(S)
           DISPLAY "AFTER-F"
           MOVE FUNCTION TEST-NUMVAL(G) TO R
           MOVE R TO R-E
           DISPLAY "Z " R-E
           STOP RUN.
