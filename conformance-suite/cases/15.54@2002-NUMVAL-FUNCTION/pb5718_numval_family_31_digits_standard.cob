      *>--- conformance-case
      *> id: pb5718_numval_family_31_digits_standard
      *> rules: [2002-AR-15.54.2-1, 2002-AR-15.54.2-2, 2002-AR-15.55.2-7,
      *>     2002-AR-15.56.2-2, 2002-RV-15.75.3-1, 2002-RV-15.76.3-1,
      *>    2014-AR-15.62.2-3, 2014-AR-15.64.2-2,
      *>    2014-AR-15.63.2-7, 2002-RV-15.77.3-1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB5718 - under ARITHMETIC IS STANDARD the NUMVAL family
      *> takes at most 31 digits, as under native arithmetic. 2002 has one
      *> cap for every mode:
      *>   §2002:15.54.2 AR1 "digit is a string of one to 31 digits"
      *>   §2002:15.54.2 AR2 "The total number of digits in argument-1
      *>     shall not exceed 31"
      *>   §2002:15.55.2 AR7 the same sentence for NUMVAL-C
      *>   §2002:15.56.2 AR2 "The total number of digits in the
      *>     significand shall not exceed 31"
      *>   §2002:15.75.3 RV1 / §2002:15.76.3 RV1 NOTE 2 "Because the
      *>     character in error for an argument that is greater that 31
      *>     digits is the 32nd digit", the position of the 32nd digit.
      *> The compiler used to give the 2002 mode STANDARD-DECIMAL's 34, so
      *> every 32-digit TEST- answer below was 0 and every NUMVAL value
      *> was returned with no exception.
      *> Expected (hand-derived):
      *>   T1 TEST-NUMVAL of 31 digits                  -> 0
      *>   T2 TEST-NUMVAL of 32 digits                  -> 32
      *>   T3 TEST-NUMVAL-C of "$" and 32 digits        -> 33
      *>   T4 TEST-NUMVAL-F of 32 significand digits E+1 -> 32
      *>   V1 NUMVAL of the 31 digits is their value
      *>   V5 NUMVAL-C of "$" and the 31 digits is their value
      *>   V6 NUMVAL-F of the 31 digits and E+0 is their value
      *>   V2, V3, V4 NUMVAL, NUMVAL-C, NUMVAL-F of the 32-digit forms
      *>     break an argument rule, so EC-ARGUMENT-FUNCTION is set
      *>     (§2002:15.2 AR13 "If the evaluation of an argument results in
      *>     an incorrect value for that argument according to the rules
      *>     specified in the function definition"); checking is on, so
      *>     the declarative reports it.
      *> A leg fails if the cap is anything but 31: 34 answers 0 at T2-T4
      *> and raises nothing at V2-V4.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5718STD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S31 PIC X(31) VALUE "1234567890123456789012345678901".
       01 S32 PIC X(32) VALUE "12345678901234567890123456789012".
       01 C32 PIC X(33) VALUE "$12345678901234567890123456789012".
       01 F32 PIC X(35) VALUE "12345678901234567890123456789012E+1".
       01 C31 PIC X(32) VALUE "$1234567890123456789012345678901".
       01 F31 PIC X(34) VALUE "1234567890123456789012345678901E+0".
       01 V PIC S9(9).
       01 R PIC 9(31).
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
           COMPUTE V = FUNCTION TEST-NUMVAL(S31)
           IF V = 0 DISPLAY "T1 OK" ELSE DISPLAY "T1 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL(S32)
           IF V = 32 DISPLAY "T2 OK" ELSE DISPLAY "T2 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-C(C32)
           IF V = 33 DISPLAY "T3 OK" ELSE DISPLAY "T3 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F(F32)
           IF V = 32 DISPLAY "T4 OK" ELSE DISPLAY "T4 BAD" END-IF
           COMPUTE R = FUNCTION NUMVAL(S31)
           IF R = 1234567890123456789012345678901
               DISPLAY "V1 OK" ELSE DISPLAY "V1 BAD" END-IF
           COMPUTE R = FUNCTION NUMVAL-C(C31)
           IF R = 1234567890123456789012345678901
               DISPLAY "V5 OK" ELSE DISPLAY "V5 BAD" END-IF
           COMPUTE R = FUNCTION NUMVAL-F(F31)
           IF R = 1234567890123456789012345678901
               DISPLAY "V6 OK" ELSE DISPLAY "V6 BAD" END-IF
           DISPLAY "V2"
           COMPUTE R = FUNCTION NUMVAL(S32)
           DISPLAY "V3"
           COMPUTE R = FUNCTION NUMVAL-C(C32)
           DISPLAY "V4"
           COMPUTE R = FUNCTION NUMVAL-F(F32)
           DISPLAY "DONE"
           STOP RUN.
