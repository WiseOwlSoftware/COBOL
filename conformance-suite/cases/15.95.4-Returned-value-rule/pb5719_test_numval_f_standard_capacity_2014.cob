      *>--- conformance-case
      *> id: pb5719_test_numval_f_standard_capacity_2014
      *> rules: [RV-15.95.4-1, 2014-RV-15.88.3-1]
      *> accept: [2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB5719 - TEST-NUMVAL-F under ARITHMETIC IS STANDARD at 2014
      *> (the mode is removed by 2023). §2014:15.88.3 RV1 NOTE 6: "If
      *> standard arithmetic, standard-decimal arithmetic, or
      *> standard-binary arithmetic is in effect, and the magnitude of the
      *> numeric value in the argument exceeds the capacity of the standard
      *> intermediate data item used for that mode of arithmetic, the
      *> returned value is the position of the first digit of the
      *> exponent". Standard arithmetic's item reaches 10**1000 - 10**968
      *> "with a precision of 32 decimal digits" (§2014:8.8.1.3.1.1), not
      *> the standard-decimal item's 10**6145 the compiler used to apply.
      *> §2014:15.64.2 AR1 "n is one, two, three, or four digits
      *> representing the exponent" and NOTE 5 puts the fifth digit in
      *> error. Expected (hand-derived, positions 1-based):
      *>   S1 "1.5E+999"   -> 0, 1.5 * 10**999 is in range
      *>   S2 "15E+999"    -> 5, 1.5 * 10**1000 exceeds it
      *>   S3 "1.5E+1234"  -> 6, four digits conform, the magnitude does not
      *>   S4 "1.5E+12345" -> 10, the fifth exponent digit (NOTE 5)
      *>   S5 "1E-1234"    -> 0, a small magnitude does not exceed the
      *>                     capacity
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5719CAP14.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC S9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1.5E+999")
           IF V = 0 DISPLAY "S1 OK" ELSE DISPLAY "S1 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F("15E+999")
           IF V = 5 DISPLAY "S2 OK" ELSE DISPLAY "S2 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1.5E+1234")
           IF V = 6 DISPLAY "S3 OK" ELSE DISPLAY "S3 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1.5E+12345")
           IF V = 10 DISPLAY "S4 OK" ELSE DISPLAY "S4 BAD" END-IF
           COMPUTE V = FUNCTION TEST-NUMVAL-F("1E-1234")
           IF V = 0 DISPLAY "S5 OK" ELSE DISPLAY "S5 BAD" END-IF
           STOP RUN.
