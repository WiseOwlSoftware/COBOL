      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5719_numval_f_three_exponent_digits
      *> rules: [2002-AR-15.56.2-1, 2002-RV-15.77.3-1]
      *> accept: [2002]
      *> main: yes
      *>---
      *> kb/Work PB5719 - a NUMVAL-F exponent has one to three digits at
      *> 2002:
      *>   §2002:15.56.2 AR1 "n is one, two, or three digits representing
      *>     the exponent"
      *>   §2002:15.77.3 RV1 NOTE 2 "the character in error for the
      *>     exponent of an argument that is greater than 3 digits is the
      *>     position of the 4th digit of the exponent"
      *>   §2002:15.2 AR13 "If the evaluation of an argument results in an
      *>     incorrect value for that argument according to the rules
      *>     specified in the function definition", EC-ARGUMENT-FUNCTION.
      *> 2014 widened n to four digits (§2014:15.64.2 AR1), and the
      *> compiler applied the 2014 width at 2002, so E1 to E3 answered 0
      *> and V2 raised nothing. Under ARITHMETIC IS STANDARD 2002 states
      *> no magnitude leg for TEST-NUMVAL-F, so S1 (1.5E+999 is far below
      *> 10**1000 - 10**968 anyway) and S2 answer as native does.
      *> Expected (hand-derived, positions 1-based):
      *>   E1 TEST-NUMVAL-F("1.5E+1234")  -> 9, the 4th exponent digit
      *>   E2 TEST-NUMVAL-F("1E-0002")    -> 7
      *>   E3 TEST-NUMVAL-F(" 2E + 1000 ") -> 10, spaces counted
      *>   E4 TEST-NUMVAL-F("1.5E+123")   -> 0, three digits conform
      *>   V1 NUMVAL-F("1.5E+002") into PIC 9(3) -> 150
      *>   V2 NUMVAL-F("1.5E+0002") -> EC-ARGUMENT-FUNCTION (declarative)
      *>   S1 under STANDARD TEST-NUMVAL-F("1.5E+999") -> 0
      *>   S2 under STANDARD TEST-NUMVAL-F("1.5E+1000") -> 9
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5719NVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC S9(9).
       01 R PIC 9(3).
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
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1.5E+1234")
           IF V = 9 DISPLAY "E1 OK" ELSE DISPLAY "E1 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1E-0002")
           IF V = 7 DISPLAY "E2 OK" ELSE DISPLAY "E2 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F(" 2E + 1000 ")
           IF V = 10 DISPLAY "E3 OK" ELSE DISPLAY "E3 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1.5E+123")
           IF V = 0 DISPLAY "E4 OK" ELSE DISPLAY "E4 BAD" END-IF
           COMPUTE R = FUNCTION NUMVAL-F("1.5E+002")
           IF R = 150 DISPLAY "V1 OK" ELSE DISPLAY "V1 BAD" END-IF
           DISPLAY "V2"
           COMPUTE R = FUNCTION NUMVAL-F("1.5E+0002")
           CALL "PB5719STD"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5719STD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC S9(9).
       PROCEDURE DIVISION.
       STD-P.
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1.5E+999")
           IF V = 0 DISPLAY "S1 OK" ELSE DISPLAY "S1 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1.5E+1000")
           IF V = 9 DISPLAY "S2 OK" ELSE DISPLAY "S2 BAD" END-IF
           GOBACK.
       END PROGRAM PB5719STD.
       END PROGRAM PB5719NVF.
