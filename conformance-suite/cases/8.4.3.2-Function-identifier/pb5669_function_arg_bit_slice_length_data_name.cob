      *>--- conformance-case
      *> id: pb5669_function_arg_bit_slice_length_data_name
      *> rules: [SR-8.4.3.2.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB5669 - §2023:8.4.3.2.3 SR14 restricts "subscripting and the leftmost position in a reference modification of
      *>   argument-1" to numeric literals for a bit argument passed BY REFERENCE, and says nothing of the length, so
      *>   B16 (9:L) with the data-name L as its length is legal. The leftmost position 9 is on a byte boundary, and the slice
      *>   conforms to the bit group formal of the same eight positions (§2023:14.8.2.3.2, "Additionally" b). The function
      *>   shows the second byte of B16, in two halves: 1010 0011. §2002:8.4.2.2.2 SR12 and §2014:8.4.2.2.2 SR14 restrict the
      *>   whole reference modification: pb5669-function-arg-bit-slice-length-data-name-refused.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N5669FF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W-B PIC 1(4).
       LINKAGE SECTION.
       01 L-G PIC 1 USAGE BIT ANY LENGTH.
       01 L-R PIC X(9).
       PROCEDURE DIVISION USING BY REFERENCE L-G RETURNING L-R.
           MOVE SPACES TO L-R
           MOVE L-G (1:4) TO W-B
           MOVE W-B TO L-R (1:4)
           MOVE L-G (5:4) TO W-B
           MOVE W-B TO L-R (6:4)
           GOBACK.
       END FUNCTION N5669FF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5669FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N5669FF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B16 PIC 1(16) USAGE BIT VALUE B"1111000010100011".
       01 WR PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION N5669FF (B16 (9:L)) TO WR
           DISPLAY "R=" WR
           STOP RUN.
       END PROGRAM N5669FM.
