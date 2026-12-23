      *>--- conformance-case
      *> id: pb8142_unsigned_sixteen_byte_receiver
      *> rules: [DOC-A.1-208, DOC-A.1-123, RV-15.45.4-1, RV-15.36.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8142 - an unsigned COMP-5 item of 16 bytes holds the
      *> values up to 2 ** 128 - 1 (DOC-A.1-208), so a value from
      *> 2 ** 127 up is stored whole, and only 2 ** 128 and more are
      *> the size error condition (§2023:14.7.5 case 3). Native
      *> arithmetic forms each value exactly (DOC-A.1-123).
      *>   A  MOVE and B  COMPUTE of INTEGER-OF-BOOLEAN of 128 ones
      *>   C  2 ** 128 - 1, an expression;  D  2 ** 127
      *>   E  the product 2E17 * 1000000000000000000003
      *>   F  the quotient (3E30 + 1) / 0.00000001
      *>   G  34!, by a MOVE
      *>   H  2 ** 128 is the size error; U keeps its 5
      *>   I  2 ** 128 - 1 is not, with the phrase
      *> A store that lands in a signed 128-bit integer keeps the 38
      *> low-order digits of each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8142R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC 9(31) COMP-5.
       01 D128 PIC 1(128).
       01 X PIC 9(18) VALUE 200000000000000000.
       01 Y PIC 9(22) VALUE 1000000000000000000003.
       01 Z PIC 9(31) VALUE 3000000000000000000000000000001.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"1" TO D128.
           MOVE FUNCTION INTEGER-OF-BOOLEAN (D128) TO U.
           DISPLAY "A " U.
           MOVE 0 TO U.
           COMPUTE U = FUNCTION INTEGER-OF-BOOLEAN (D128).
           DISPLAY "B " U.
           MOVE 0 TO U.
           COMPUTE U = 2 ** 128 - 1.
           DISPLAY "C " U.
           COMPUTE U = 2 ** 127.
           DISPLAY "D " U.
           COMPUTE U = X * Y.
           DISPLAY "E " U.
           COMPUTE U = Z / 0.00000001.
           DISPLAY "F " U.
           MOVE FUNCTION FACTORIAL (34) TO U.
           DISPLAY "G " U.
           MOVE 5 TO U.
           COMPUTE U = 2 ** 128
               ON SIZE ERROR DISPLAY "H SIZE ERROR " U
               NOT ON SIZE ERROR DISPLAY "H STORED " U
           END-COMPUTE.
           COMPUTE U = 2 ** 128 - 1
               ON SIZE ERROR DISPLAY "I SIZE ERROR " U
               NOT ON SIZE ERROR DISPLAY "I STORED " U
           END-COMPUTE.
           STOP RUN.
