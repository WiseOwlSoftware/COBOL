      *>--- conformance-case
      *> id: pb8140_integer_of_boolean_standard_decimal
      *> rules: [RV-15.45.4-1, 2014-RV-15.41.3-1, RV-15.4.1-1, 2014-GR-11.9.4.2-4, GR-11.9.5.2-3,
      *>    RV-15.4.1-p3]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB8140 - under ARITHMETIC IS STANDARD-DECIMAL the value
      *> of INTEGER-OF-BOOLEAN, of any number of positions
      *> (§2023:15.45.4 RV1; §2014:15.41.3 RV1), is held in the
      *> standard-decimal intermediate form (§2023:15.4.1;
      *> §2014:15.4.1): 34 digits, a longer value rounded
      *> (§2023:8.8.1.5.2 GR1; §2014:8.8.1.5.1 GR1), to nearest and away
      *> from zero where no phrase says otherwise (§2023:11.9.11.2;
      *> §2014:11.9.9.2).
      *>   2**127 - 1 and 2**127, 39 digits, both round to
      *>     1701411834604692317316873037158841E5;
      *>   2**128 - 1 to 3402823669209384634633746074317682E5;
      *>   200 bits 1010...10, 61 digits, to
      *>   1071292029505993517027974728227442E27.
      *>   A-D  COMPUTE over a power of ten, truncated at the store.
      *>   E-H  MOVE keeps the low-order 31 digits of the rounded value.
      *>   I    the two 39-digit values are equal.
      *>   J    2**113 - 1, 35 digits ending 0191, is rounded too, to
      *>        34 digits: it ends 0190.
      *>   K    100 one bits, 31 digits, are held exactly.
      *>   L    MOD of the rounded 2**128 - 1 by 1000000007 is the
      *>        expression's value (§2023:15.64.4 RV1), each operation
      *>        rounded to 34 digits.
      *>   M    BOOLEAN-OF-INTEGER of the rounded value has its bits
      *>        (§2023:15.13.4 RV1), so it is not the item again.
      *> A 128-bit carrier ends the run at B; an unrounded one fails E,
      *> I and J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8140D.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B127 PIC 1(127) USAGE BIT.
       01 B128 PIC 1(128) USAGE BIT.
       01 D128 PIC 1(128).
       01 C128 PIC 1(128).
       01 B200 PIC 1(200) USAGE BIT.
       01 B113 PIC 1(113) USAGE BIT.
       01 B100 PIC 1(100) USAGE BIT.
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
           MOVE ALL B"1" TO B113.
           MOVE ALL B"1" TO B100.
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
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B127) TO R.
           MOVE R TO R-E.
           DISPLAY "E " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B128) TO R.
           MOVE R TO R-E.
           DISPLAY "F " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (D128) TO R.
           MOVE R TO R-E.
           DISPLAY "G " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B200) TO R.
           MOVE R TO R-E.
           DISPLAY "H " R-E.
           IF FUNCTION INTEGER-OF-BOOLEAN (B128) =
               FUNCTION INTEGER-OF-BOOLEAN (B127)
               DISPLAY "I EQUAL"
           ELSE
               DISPLAY "I NOT EQUAL"
           END-IF.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B113) TO R.
           MOVE R TO R-E.
           DISPLAY "J " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B100) TO R.
           MOVE R TO R-E.
           DISPLAY "K " R-E.
           COMPUTE M = FUNCTION MOD (
               FUNCTION INTEGER-OF-BOOLEAN (D128) 1000000007).
           MOVE M TO M-E.
           DISPLAY "L " M-E.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (
               FUNCTION INTEGER-OF-BOOLEAN (B128) 128) TO C128.
           IF C128 (109:20) = B"11111110100110100000"
               DISPLAY "M LOW BITS OF THE ROUNDED VALUE"
           ELSE
               DISPLAY "M OTHER BITS"
           END-IF.
           STOP RUN.
