      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c08_data_not_finite_standard_float
      *> rules: [GR-14.6.13.2-3]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:14.6.13.2 GR3 — EC-DATA-NOT-FINITE for a STANDARD float
      *> sending operand, and its class/sign/same-usage-MOVE exemptions
      *> GR3: "When a sending operand is described with a standard
      *>   floating-point usage, and the content of the sending operand
      *>   would evaluate to true in an infinity class condition or to
      *>   true in a FLOAT-NOT-A-NUMBER class condition, the
      *>   EC-DATA-NOT-FINITE exception condition is set to exist,
      *>   except in the following circumstances: - a sending item is
      *>   referenced in a class condition, or - a sending item is
      *>   referenced in a sign condition, or - the sending and
      *>   receiving items in a MOVE statement are defined with the same
      *>   standard floating-point usage specification, with the
      *>   exception of endianness, or - a sending item is processed in
      *>   a VALIDATE statement."
      *> cite.py:
      *>   OK  §2023:14.6.13.2 GR3  (Incompatible data)  [raise sentence]
      *>   OK  §2023:14.6.13.2 GR3  (Incompatible data)  [sign exemption]
      *>   OK  §2023:14.6.13.2 GR3  (Incompatible data)  [same-usage MOVE]
      *>   OK  §2023:14.6.13.1.3 GR5  (Fatal exception conditions) [USE
      *>       declarative executed; Table 13: EC-DATA-NOT-FINITE Fatal]
      *>   OK  §2023:14.9.33.4 GR2a  (General rules) "the implicit CONTINUE
      *>       statement immediately follows the end of the statement
      *>       that was executing when control was transferred to the
      *>       exception processing procedure"
      *> Checking is ON; the USE declarative prints the EC and RESUMEs
      *> AT NEXT STATEMENT, so a raise shows as a CAUGHT= line and the
      *> rest of the raising statement (an IF branch) is skipped.
      *> FN holds a NaN, FI +infinity (SET CONTENT OF ... TO ...).
      *> VALIDATE is A.4 optional and not claimed: that exemption is
      *> not exercised.
      *> DERIVATION OF EVERY EXPECTED LINE:
      *> CLASS-NAN=Y   FN in a FLOAT-NOT-A-NUMBER class condition:
      *>               exempt (class condition) - no CAUGHT, true.
      *> CLASS-INF=Y   FI in a FLOAT-INFINITY class condition: exempt.
      *> SIGN-POS=Y    FI in a sign condition: exempt; +inf > 0.
      *> SAME-USAGE    MOVE FN to GL (FLOAT-BINARY-64 HIGH-ORDER-LEFT)
      *>               and to GR (FLOAT-BINARY-64 HIGH-ORDER-RIGHT):
      *>               same standard usage, endianness excepted - both
      *>               exempt, no CAUGHT line precedes this one.
      *> CAUGHT=EC-DATA-NOT-FINITE  MOVE FN TO K: K is FLOAT-BINARY-32,
      *>               a DIFFERENT standard usage - not exempt, raised.
      *> M1
      *> CAUGHT=EC-DATA-NOT-FINITE  MOVE FI TO N (numeric display):
      *>               not a float receiver - raised.
      *> M2
      *> CAUGHT=EC-DATA-NOT-FINITE  IF FI > 0: a relation condition is
      *>               neither a class nor a sign condition - raised;
      *>               RESUME skips to after END-IF, so no REL-TRUE.
      *> M3
      *> CAUGHT=EC-DATA-NOT-FINITE  COMPUTE N = FN + 1: arithmetic
      *>               operand - raised.
      *> DONE
       >>TURN EC-DATA-NOT-FINITE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C08K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FN USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
       01 FI USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
       01 GL USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
       01 GR USAGE FLOAT-BINARY-64 HIGH-ORDER-RIGHT.
       01 K  USAGE FLOAT-BINARY-32.
       01 N  PIC S9(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET CONTENT OF FN TO FLOAT-NOT-A-NUMBER.
           SET CONTENT OF FI TO FLOAT-INFINITY.
           IF FN IS FLOAT-NOT-A-NUMBER
              DISPLAY "CLASS-NAN=Y"
           ELSE
              DISPLAY "CLASS-NAN=N"
           END-IF.
           IF FI IS FLOAT-INFINITY
              DISPLAY "CLASS-INF=Y"
           ELSE
              DISPLAY "CLASS-INF=N"
           END-IF.
           IF FI IS POSITIVE
              DISPLAY "SIGN-POS=Y"
           ELSE
              DISPLAY "SIGN-POS=N"
           END-IF.
           MOVE FN TO GL.
           MOVE FN TO GR.
           DISPLAY "SAME-USAGE".
           MOVE FN TO K.
           DISPLAY "M1".
           MOVE FI TO N.
           DISPLAY "M2".
           IF FI > 0
              DISPLAY "REL-TRUE"
           END-IF.
           DISPLAY "M3".
           COMPUTE N = FN + 1.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM L1C08K.
      *>--- test
      *> id: pb6042_standard_float_argument_below_2014
      *> rules: [GR-14.6.13.2-3]
      *> portable: unverified
      *>---
      *> KB/WORK PB6042, THE EDITION BOUNDARY: §2023:14.6.13.2 GR3 IS
      *> A RULE ABOUT A SENDING OPERAND "DESCRIBED WITH A STANDARD
      *> FLOATING-POINT USAGE", AND FLOAT-BINARY-64 FIRST APPEARS IN
      *> COBOL 2014. AT 2002 THE USAGE CLAUSE BELOW IS REFUSED, SO NO
      *> PROGRAM OF THAT EDITION REACHES THE NAN-ARGUMENT RULE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6042N02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE FLOAT-BINARY-64.
       01 S USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
           COMPUTE S = FUNCTION MAX (X 1).
           STOP RUN.
      *>--- test
      *> id: pb6042_nan_argument_is_not_a_domain_breach
      *> rules: [GR-14.6.13.2-3, RV-15.59.4-1, AR-15.84.3-2]
      *> accept: [2014, 2023]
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
           GOBACK.
       >>TURN EC-DATA-NOT-FINITE CHECKING ON
       CHECKED-P.
           COMPUTE S = FUNCTION MAX (X Y).
       END PROGRAM PB6042NAN.
