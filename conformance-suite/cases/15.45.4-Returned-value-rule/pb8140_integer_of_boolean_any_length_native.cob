      *>--- conformance-case
      *> id: pb8140_integer_of_boolean_any_length_native
      *> rules: [RV-15.45.4-1, 2002-RV-15.35.3-1, 2014-RV-15.41.3-1,
      *>    RV-15.13.4-1, DOC-A.1-123]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8140 - the returned value of INTEGER-OF-BOOLEAN is
      *> "the unsigned binary value represented by the same bit
      *> configuration as argument-1" for an argument of any number of
      *> positions (§2023:15.45.4 RV1; §2014:15.41.3 RV1; §2002:15.35.3
      *> RV1). Native arithmetic forms integers exactly (DOC-A.1-123).
      *> The items: B127 all ones, 2**127 - 1; B128 a one and 127 zeros,
      *> 2**127 (§2023:14.9.25.4 GR6 fills on the right with zeros);
      *> D128 all ones, 2**128 - 1; B200 100 pairs 10, 2 * (4**100 - 1)
      *> / 3; B300 all ones, 2**300 - 1. Expected values:
      *> arbitrary-precision integers.
      *>   A-E  COMPUTE of the value over a power of ten, truncated.
      *>   F-J  MOVE to 31 digits keeps the low-order 31
      *>        (§2023:14.9.25.4 GR6).
      *>   K    one MOVE to three receivers stores what F-J store.
      *>   L-N  relations: 2**127 is one more than B127's value.
      *>   O P  the value as an argument of MOD and REM.
      *>   Q R  BOOLEAN-OF-INTEGER of the value is the item again, "the
      *>        same bit configuration" (§2023:15.13.4 RV1).
      *>   S    EVALUATE of the value (2**128 - 1).
      *>   T    a boolean expression as the argument.
      *>   U    the value as the greater of two arguments of MAX.
      *>   V    a size error: 39 digits in 31 (§2023:14.7.5).
      *> A 128-bit carrier ends the run at B, or wraps to a negative or
      *> a cut value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8140N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B127 PIC 1(127) USAGE BIT.
       01 B128 PIC 1(128) USAGE BIT.
       01 D128 PIC 1(128).
       01 C128 PIC 1(128).
       01 B200 PIC 1(200) USAGE BIT.
       01 B300 PIC 1(300) USAGE BIT.
       01 C300 PIC 1(300) USAGE BIT.
       01 R PIC 9(31).
       01 Q PIC 9(31).
       01 S5 PIC 9(5).
       01 M PIC 9(12).
       01 R-E PIC Z(30)9.
       01 Q-E PIC Z(30)9.
       01 S5-E PIC Z(4)9.
       01 M-E PIC Z(11)9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"1" TO B127.
           MOVE B"1" TO B128.
           MOVE ALL B"1" TO D128.
           MOVE ALL B"10" TO B200.
           MOVE ALL B"1" TO B300.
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
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN (B300) / 10 ** 60.
           MOVE R TO R-E.
           DISPLAY "E " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B127) TO R.
           MOVE R TO R-E.
           DISPLAY "F " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B128) TO R.
           MOVE R TO R-E.
           DISPLAY "G " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (D128) TO R.
           MOVE R TO R-E.
           DISPLAY "H " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B200) TO R.
           MOVE R TO R-E.
           DISPLAY "I " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B300) TO R.
           MOVE R TO R-E.
           DISPLAY "J " R-E.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (B300) TO R Q S5.
           MOVE R TO R-E.
           MOVE Q TO Q-E.
           MOVE S5 TO S5-E.
           DISPLAY "K " R-E " " Q-E " " S5-E.
           IF FUNCTION INTEGER-OF-BOOLEAN (B128) >
               FUNCTION INTEGER-OF-BOOLEAN (B127)
               DISPLAY "L GREATER"
           ELSE
               DISPLAY "L NOT GREATER"
           END-IF.
           IF FUNCTION INTEGER-OF-BOOLEAN (B128) - 1 =
               FUNCTION INTEGER-OF-BOOLEAN (B127)
               DISPLAY "M EQUAL"
           ELSE
               DISPLAY "M NOT EQUAL"
           END-IF.
           IF FUNCTION INTEGER-OF-BOOLEAN (B300) = 2 ** 300 - 1
               DISPLAY "N EQUAL"
           ELSE
               DISPLAY "N NOT EQUAL"
           END-IF.
           COMPUTE M = FUNCTION MOD (
               FUNCTION INTEGER-OF-BOOLEAN (D128) 1000000007).
           MOVE M TO M-E.
           DISPLAY "O " M-E.
           COMPUTE M = FUNCTION REM (
               FUNCTION INTEGER-OF-BOOLEAN (B300) 1000000007).
           MOVE M TO M-E.
           DISPLAY "P " M-E.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (
               FUNCTION INTEGER-OF-BOOLEAN (D128) 128) TO C128.
           IF C128 = D128
               DISPLAY "Q SAME"
           ELSE
               DISPLAY "Q DIFFERENT"
           END-IF.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (
               FUNCTION INTEGER-OF-BOOLEAN (B300) 300) TO C300.
           IF C300 = B300
               DISPLAY "R SAME"
           ELSE
               DISPLAY "R DIFFERENT"
           END-IF.
           EVALUATE FUNCTION INTEGER-OF-BOOLEAN (D128)
               WHEN 2 ** 128 - 2
                   DISPLAY "S ONE LESS"
               WHEN 2 ** 128 - 1
                   DISPLAY "S MATCH"
               WHEN OTHER
                   DISPLAY "S NO MATCH"
           END-EVALUATE.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN (B128 B-OR D128)
               / 10 ** 8.
           MOVE R TO R-E.
           DISPLAY "T " R-E.
           COMPUTE R = FUNCTION MAX (
               FUNCTION INTEGER-OF-BOOLEAN (B128) 5) / 10 ** 8.
           MOVE R TO R-E.
           DISPLAY "U " R-E.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN (B128)
               ON SIZE ERROR
                   DISPLAY "V SIZE ERROR"
               NOT ON SIZE ERROR
                   DISPLAY "V STORED"
           END-COMPUTE.
           STOP RUN.
