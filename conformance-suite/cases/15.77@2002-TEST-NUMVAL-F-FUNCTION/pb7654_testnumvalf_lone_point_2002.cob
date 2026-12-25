      *>--- conformance-case
      *> id: pb7654_testnumvalf_lone_point_2002
      *> rules: [2002-RV-15.77.3-1, 2002-AR-15.56.2-1,
      *>     2002-RV-15.5-T22.72]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7654 - a space after a decimal point that no digit
      *> precedes. §2002:15.56.2 AR1's figure gives the significand as
      *> "digit [ . [ digit ] ]" or ". digit", and its [ space ] stands
      *> only around the sign and after the whole significand, so the
      *> digit of ". digit" follows the point at once. 2002 has no rule
      *> that ignores other embedded spaces (that is §2014:15.64.2 AR5).
      *> §2002:15.77.3 RV1b answers the position of the first character
      *> in error, RV1c LENGTH+1 when the content is valid but
      *> incomplete (NOTE 4: the string ' +.'). Expected (1-based):
      *>   A " . 5" in X(12)  -> 3, the space after the point
      *>   B " +." in X(12)   -> 4, the first space after the point
      *>   C "+ ." in X(12)   -> 4
      *>   D the literal " +." -> 4, LENGTH+1 (nothing follows the
      *>     point)
      *>   E ". E+1"          -> 2, the space after the point
      *>   F " .5 "           -> 0 (the controls F and G conform)
      *>   G "+ .5E+1"        -> 0
      *> A scan that took the space after a lone point as a trailing
      *> space answers 4, 13 and 13 for A, B and C. NUMVAL-F of an
      *> argument that does not conform raises EC-ARGUMENT-FUNCTION
      *> (§2002:15.56.2 AR1 with §2002:15.2): H is " . 5" (the
      *> declarative runs), I the conforming " .5 " (no exception,
      *> 0.50). J, spaces only, and K, a group of no element and so
      *> zero-length, are both in NOTE 4 of RV1: LENGTH + 1, that is
      *> 4 and 1.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7654A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   PIC X(12).
       01 R   PIC 9(3).
       01 R-E PIC ZZ9.
       01 V   PIC 9V99 VALUE 9.99.
       01 V-E PIC 9.99.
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
           MOVE FUNCTION TEST-NUMVAL-F(". E+1") TO R
           MOVE R TO R-E
           DISPLAY "E " R-E
           MOVE FUNCTION TEST-NUMVAL-F(" .5 ") TO R
           MOVE R TO R-E
           DISPLAY "F " R-E
           MOVE FUNCTION TEST-NUMVAL-F("+ .5E+1") TO R
           MOVE R TO R-E
           DISPLAY "G " R-E
           MOVE " . 5" TO S
           DISPLAY "H"
           COMPUTE V = FUNCTION NUMVAL-F(S)
           DISPLAY "AFTER-H"
           MOVE " .5 " TO S
           COMPUTE V = FUNCTION NUMVAL-F(S)
           MOVE V TO V-E
           DISPLAY "I " V-E
           MOVE FUNCTION TEST-NUMVAL-F("   ") TO R
           MOVE R TO R-E
           DISPLAY "J " R-E
           MOVE FUNCTION TEST-NUMVAL-F(G) TO R
           MOVE R TO R-E
           DISPLAY "K " R-E
           STOP RUN.
