      *>--- conformance-case
      *> id: 2002-RV-15_11_3-1
      *> rules: [2002-FMT-15.11.1, 2002-RV-15.11.3-1,
      *>    2014-RV-15.12.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.11.1: FUNCTION BOOLEAN-OF-INTEGER ( argument-1
      *> argument-2 ). §2002:15.11.3 1): the result "has the same bit
      *> configuration as the binary representation of the value of
      *> argument-1, where the rightmost boolean position is the
      *> low-order binary digit. The boolean value is zero-filled or
      *> truncated on the left, if necessary, in order to return a
      *> boolean item whose length is specified by argument-2". 5 is
      *> 101 and 544 is 1000100000 in binary: 5 in eight positions
      *> gets five zeros on the left, 544 in six positions keeps its
      *> last six digits, and 256 in eight positions is all zeros.
      *> "The returned value is a boolean item of usage bit": eight
      *> positions take as many bytes as an item PIC 1(8) USAGE BIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOIVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(3) VALUE 544.
       01 BB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BOOLEAN-OF-INTEGER (5 8) = B"00000101" AND
                  FUNCTION LENGTH (FUNCTION BOOLEAN-OF-INTEGER (5 8))
                  = 8
               DISPLAY "ZERO FILL OK"
           ELSE
               DISPLAY "ZERO FILL WRONG"
           END-IF
           IF FUNCTION BOOLEAN-OF-INTEGER (I 6) = B"100000" AND
                  FUNCTION LENGTH (FUNCTION BOOLEAN-OF-INTEGER (I 6))
                  = 6
               DISPLAY "TRUNCATION OK"
           ELSE
               DISPLAY "TRUNCATION WRONG"
           END-IF
           IF FUNCTION BOOLEAN-OF-INTEGER (256 8) = B"00000000"
               DISPLAY "ALL ZERO OK"
           ELSE
               DISPLAY "ALL ZERO WRONG"
           END-IF
           IF FUNCTION BOOLEAN-OF-INTEGER (5 3) = B"101"
               DISPLAY "EXACT OK"
           ELSE
               DISPLAY "EXACT WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH 
              (FUNCTION BOOLEAN-OF-INTEGER (5 8)) =
              FUNCTION BYTE-LENGTH (BB)
               DISPLAY "USAGE BIT OK"
           ELSE
               DISPLAY "USAGE BIT WRONG"
           END-IF
           STOP RUN.
