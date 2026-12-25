      *>--- conformance-case
      *> id: pb6042_nan_argument_is_not_a_domain_breach
      *> rules: [GR-14.6.13.2-3, RV-15.59.4-1, AR-15.84.3-2,
      *>    2014-SR-11.9.7.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> KB/WORK PB6042: A NAN ARGUMENT OF A FUNCTION IS A VALUE, NOT AN
      *> ARGUMENT-DOMAIN BREACH, UNLESS THE FUNCTION HAS A VALUE DOMAIN.
      *> ISO §2023:14.6.13.2 GR3: "When a sending operand is described
      *>   with a standard floating-point usage, and the content of the
      *>   sending operand would evaluate to true in an infinity class
      *>   condition or to true in a FLOAT-NOT-A-NUMBER class condition,
      *>   the EC-DATA-NOT-FINITE exception condition is set to exist"
      *>   (a function argument is none of its four exemptions).
      *> ISO §2023:14.6.13.1.1 NOTE 3: "An exception condition is set to
      *>   exist only if checking for that condition is enabled".
      *> ISO §2023:15.59.4 RV1: "The returned value is the content of
      *>   the argument-1 having the greatest value."
      *> ISO §2023:15.7.3 AR1: "Argument-1 shall be of class numeric."
      *>   (ABS has no rule on argument-1's VALUE.)
      *> ISO §2023:15.84.3 AR2: "The value of argument-1 shall be zero
      *>   or positive." A NaN is neither, so it is an incorrect value
      *>   and §2023:15.3 AR14 sets EC-ARGUMENT-FUNCTION.
      *> X HOLDS A NAN. EC-ARGUMENT-FUNCTION CHECKING IS ON THROUGHOUT,
      *> EC-DATA-NOT-FINITE OFF UNTIL THE LAST LEG. THE DECLARATIVE
      *> PRINTS THE CONDITION AND RESUMES AT THE NEXT STATEMENT.
      *> DERIVATION OF EVERY EXPECTED LINE (HOW EACH LEG CAN FAIL):
      *> MAX=NAN   MAX (X Y): NO EC-DATA-NOT-FINITE (NOT ENABLED), NO
      *>           ARGUMENT RULE BROKEN, SO NOTHING IS RAISED; THE NAN
      *>           IS UNORDERED, SO THE LEFTMOST ARGUMENT X STAYS
      *>           SELECTED (PB2635) AND S RECEIVES ITS CONTENT, A NAN.
      *>           FAILS IF THE NAN RESULT IS READ AS A DOMAIN BREACH
      *>           (A CAUGHT=EC-ARGUMENT-FUNCTION LINE, S STAYS 5).
      *> MIN=ONE   MIN (Y X): Y IS SELECTED, NOTHING RAISED.
      *> ABS=NAN   ABS (X): NO VALUE RULE TO BREAK; THE NAN TRANSFERS
      *>           UNCHANGED (DOC-A.1-70) AND NOTHING IS RAISED.
      *> SIN=NAN   SIN (X): THE SAME, FOR A BINARY64-FAMILY BODY.
      *>           THE ABS AND SIN LINES ARE COBOL-2014'S. AT COBOL-2023
      *>           §2023:15.3 ALSO SETS EC-ARGUMENT-FUNCTION FOR "AN
      *>           INCORRECT VALUE ... FOR THE RETURNED VALUE", AND A NAN
      *>           HAS NO SINE BETWEEN -1 AND +1 (§2023:15.82.4 RV1) AND
      *>           IS IN NEITHER CASE OF §2023:15.7.4 RV1, SO EACH IS
      *>           CAUGHT AND S KEEPS 5 (KB/WORK PB9757).
      *> CAUGHT=EC-ARGUMENT-FUNCTION  SQRT (X): A NAN BREAKS AR2.
      *> CAUGHT=EC-ARGUMENT-FUNCTION  ACOS (2): THE DOMAIN SCREEN THE
      *>           FIX KEEPS (§2023:15.8.3 AR2).
      *> CAUGHT=EC-DATA-NOT-FINITE    MAX (X Y) WITH EC-DATA-NOT-FINITE
      *>           CHECKING ON: RAISED AT X'S REFERENCE (GR3).
      *> DONE
       >>TURN EC-DATA-NOT-FINITE CHECKING OFF
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6042NAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X(8).
       01 X REDEFINES B USAGE FLOAT-BINARY-64.
       01 Y USAGE FLOAT-BINARY-64 VALUE 1.
       01 S USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE X"7FF8000000000000" TO B.
           MOVE 5 TO S.
           COMPUTE S = FUNCTION MAX (X Y).
           IF S IS FLOAT-NOT-A-NUMBER
               DISPLAY "MAX=NAN"
           ELSE
               DISPLAY "MAX=NOT-NAN"
           END-IF.
           MOVE 5 TO S.
           COMPUTE S = FUNCTION MIN (Y X).
           IF S = 1
               DISPLAY "MIN=ONE"
           ELSE
               DISPLAY "MIN=NOT-ONE"
           END-IF.
           MOVE 5 TO S.
           COMPUTE S = FUNCTION ABS (X).
           IF S IS FLOAT-NOT-A-NUMBER
               DISPLAY "ABS=NAN"
           ELSE
               DISPLAY "ABS=NOT-NAN"
           END-IF.
           MOVE 5 TO S.
           COMPUTE S = FUNCTION SIN (X).
           IF S IS FLOAT-NOT-A-NUMBER
               DISPLAY "SIN=NAN"
           ELSE
               DISPLAY "SIN=NOT-NAN"
           END-IF.
           COMPUTE S = FUNCTION SQRT (X).
           COMPUTE S = FUNCTION ACOS (2).
           PERFORM CHECKED-P.
           DISPLAY "DONE".
           STOP RUN.
       >>TURN EC-DATA-NOT-FINITE CHECKING ON
       CHECKED-P.
           COMPUTE S = FUNCTION MAX (X Y).
