      *>--- conformance-case
      *> id: pb8140_integer_of_boolean_standard_arithmetic
      *> rules: [2002-RV-15.35.3-1, 2014-RV-15.41.3-1,
      *>    2002-RV-15.3.1-p3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB8140 - under ARITHMETIC IS STANDARD the value of
      *> INTEGER-OF-BOOLEAN, of any number of positions (§2002:15.35.3
      *> RV1; §2014:15.41.3 RV1), is in a temporary standard
      *> intermediate data item (§2002:15.3.1), "with a precision of 32
      *> decimal digits" (§2002:8.8.1.3.1.1), which is rounded to 31
      *> digits when it is compared and when it is moved to a resultant
      *> without the ROUNDED phrase (§2002:8.8.1.3.1.3 situations 1 and
      *> 3).
      *>   A-D  2**127 - 1, 2**127, 2**128 - 1 and 200 bits 1010...10
      *>        over a power of ten, the 32-digit quotient rounded to 31
      *>        digits and truncated at the store.
      *>   E    MOVE of 2**130 =
      *>        1361129467683753853853498429727072845824: its 32 digits,
      *>        the last of them 0, are kept whether or not the move
      *>        rounds to 31; the low-order 31 digits are stored.
      *>   F    2**127 = 2**127 - 1 in 31 digits.
      *>   G    a comparison of 2**127 and 2**128 - 1.
      *>   H    MOD of 2**130 by 1000 is 0 in 32 digits (exactly 824).
      *> A 128-bit carrier ends the run at B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8140S.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B127 PIC 1(127) USAGE BIT.
       01 B128 PIC 1(128) USAGE BIT.
       01 D128 PIC 1(128).
       01 B131 PIC 1(131) USAGE BIT.
       01 B200 PIC 1(200) USAGE BIT.
       01 R PIC 9(31).
       01 M PIC 9(12).
       01 R-E PIC Z(30)9.
       01 M-E PIC Z(11)9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"1" TO B127.
           MOVE B"1" TO B128.
           MOVE ALL B"1" TO D128.
           MOVE ALL B"10" TO B200.
           MOVE B"1" TO B131.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN (B127) / 10 ** 8.
           MOVE R TO R-E.
           DISPLAY "A " R-E.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN (B128) / 10 ** 8.
           MOVE R TO R-E.
           DISPLAY "B " R-E.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN (D128) / 10 ** 8.
           MOVE R TO R-E.
           DISPLAY "C " R-E.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN (B200) / 10 ** 30.
           MOVE R TO R-E.
           DISPLAY "D " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B131) TO R.
           MOVE R TO R-E.
           DISPLAY "E " R-E.
           IF FUNCTION INTEGER-OF-BOOLEAN (B128) =
               FUNCTION INTEGER-OF-BOOLEAN (B127)
               DISPLAY "F EQUAL"
           ELSE
               DISPLAY "F NOT EQUAL"
           END-IF.
           IF FUNCTION INTEGER-OF-BOOLEAN (B128) <
               FUNCTION INTEGER-OF-BOOLEAN (D128)
               DISPLAY "G LESS"
           ELSE
               DISPLAY "G NOT LESS"
           END-IF.
           COMPUTE M = FUNCTION MOD (
               FUNCTION INTEGER-OF-BOOLEAN (B131) 1000).
           MOVE M TO M-E.
           DISPLAY "H " M-E.
           STOP RUN.
