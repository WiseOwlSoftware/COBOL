*>--- conformance-case
*> id: pb121_test_numval_f_positions
*> rules: [RV-15.95.4-1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB121 — TEST-NUMVAL-F's ISO 15.95.4 r1 b)/c) dispatch under NATIVE arithmetic. Leg b: "if one
      *> or more characters are in error, the position of the first character in error" — a scan that broke on
      *> a real character reports THAT character even when no significand digit was scanned ("--1" -> 2: the
      *> second sign; "ABC" -> 1). Leg c ("Otherwise" - LENGTH+1) covers only no-character-in-error shapes; the
      *> defect returned LENGTH+1 for both. And r1 b) 6's capacity leg names ONLY the standard arithmetic
      *> modes, so under native arithmetic "1E+999" CONFORMS (0) — pinning the mode gate from the native side.
      *> The test runs at 2002, where the exponent has "one, two, or three digits" (§2002:15.56.2 AR1) and "the
      *> character in error for the exponent of an argument that is greater than 3 digits is the position of the
      *> 4th digit of the exponent" (§2002:15.77.3 RV1 NOTE 2), so "1E+9999" is 7 (kb/Work PB5719).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB121NP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       01  R-E PIC +999999999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F("--1")
           IF R = 2 DISPLAY "SIGN OK" ELSE
           MOVE R TO R-E
           DISPLAY "SIGN BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("ABC")
           IF R = 1 DISPLAY "ALPH OK" ELSE
           MOVE R TO R-E
           DISPLAY "ALPH BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("+.A")
           IF R = 3 DISPLAY "INCH OK" ELSE
           MOVE R TO R-E
           DISPLAY "INCH BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(" +.")
           IF R = 4 DISPLAY "INCO OK" ELSE
           MOVE R TO R-E
           DISPLAY "INCO BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+999")
           IF R = 0 DISPLAY "NCAP OK" ELSE
           MOVE R TO R-E
           DISPLAY "NCAP BAD " R-E END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+9999")
           IF R = 7 DISPLAY "NEXP OK" ELSE
           MOVE R TO R-E
           DISPLAY "NEXP BAD " R-E END-IF
           STOP RUN.
