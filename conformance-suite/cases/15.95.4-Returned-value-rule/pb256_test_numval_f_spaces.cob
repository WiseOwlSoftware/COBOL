*>--- conformance-case
*> id: pb256_test_numval_f_spaces
*> rules: [RV-15.95.4-1, 2014-RV-15.88.3-1, 2014-RV-15.6-T22.82]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB256, PB7481 - spaces in a NUMVAL-F argument, as TEST-NUMVAL-F reads them.
      *> §2023:15.95.1: TEST-NUMVAL-F "verifies that the contents of argument-1 conform to the
      *> specification for argument-1 of the NUMVAL-F function", and §2023:15.95.4 RV1a imports
      *> §2023:15.69.3 whole.
      *> §2023:15.69.3 AR5 - "Leading and trailing spaces in argument-1 are ignored. Embedded spaces in
      *> argument-1 are ignored except between the first numeric digit and the last digit that precedes
      *> a letter 'E'". The except-clause spans the significand alone: a space inside it is an error, and
      *> RV1b 1 puts the error at "the first non-space character following the spaces" ("0 1E+2" -> 3).
      *> A space inside the exponent's n is ignored, and the digits around it are one n. RV1b 1 is a leg
      *> of RV1b, which applies only to content that does not conform, so it does not reach those spaces.
      *> Under native arithmetic (n is one to four digits, AR1):
      *>   EIN4  "1E+1 234"    -> 0   n = 1234
      *>   EIN5  "1E+1 2345"   -> 9   n = 12345: its fifth digit, at 9, is in error
      *>   ESIG  "1E + 1 2"    -> 0   n = 12, the other spaces in the figure's own slots
      *>   EFIVE "1E+12345"    -> 8   the fifth exponent digit
      *>   EBEF  "1E+ 1234"    -> 0   the figure's space-string between the exponent sign and n
      *>   EAFT  "1E+1234 "    -> 0   the trailing space-string
      *>   SIG1  "0 1E+2"      -> 3   RV1b 1's own example
      *>   SIG2  "1 2E+3"      -> 3   the same rule one position along
      *>   ALLSP " + 1.5E + 1 " -> 0  every space in a figure-licensed slot
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256FSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+1 234")
           IF R = 0 DISPLAY "EIN4 OK" ELSE DISPLAY "EIN4 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+1 2345")
           IF R = 9 DISPLAY "EIN5 OK" ELSE DISPLAY "EIN5 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E + 1 2")
           IF R = 0 DISPLAY "ESIG OK" ELSE DISPLAY "ESIG BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+12345")
           IF R = 8 DISPLAY "EFIVE OK" ELSE DISPLAY "EFIVE BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+ 1234")
           IF R = 0 DISPLAY "EBEF OK" ELSE DISPLAY "EBEF BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+1234 ")
           IF R = 0 DISPLAY "EAFT OK" ELSE DISPLAY "EAFT BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("0 1E+2")
           IF R = 3 DISPLAY "SIG1 OK" ELSE DISPLAY "SIG1 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1 2E+3")
           IF R = 3 DISPLAY "SIG2 OK" ELSE DISPLAY "SIG2 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(" + 1.5E + 1 ")
           IF R = 0 DISPLAY "ALLSP OK" ELSE DISPLAY "ALLSP BAD " R END-IF
           STOP RUN.
       END PROGRAM PB256FSP.
