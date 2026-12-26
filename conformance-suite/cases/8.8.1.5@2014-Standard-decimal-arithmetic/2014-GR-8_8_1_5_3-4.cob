      *>--- conformance-case
      *> id: 2014-GR-8_8_1_5_3-4
      *> rules: [2014-GR-8.8.1.5.3-4, GR-8.8.1.5.4-4]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.5.4 GR4 (§2014:8.8.1.5.3 GR4): "When both operand-1
      *> and operand-2 are equal to zero, the EC-SIZE-EXPONENTIATION
      *> exception condition is set to exist." 0 ** 0 takes the SIZE
      *> ERROR phrase and leaves X at 5.
      *> Fails if 0 ** 0 is 1, or if a zero operand-1 alone raises the
      *> condition.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDZZ.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 0.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 3.
       01 X PIC 9(3) VALUE 5.
       01  X-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE X = A ** B
               ON SIZE ERROR
                   DISPLAY "SIZE [" FUNCTION EXCEPTION-STATUS "]"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY "X=" X-E
      *> Both have to be zero: 0 ** 3 is 0 * 0 * 0, and no exception
      *> condition exists.
           COMPUTE X = A ** C
               ON SIZE ERROR
                   DISPLAY "SIZE [" FUNCTION EXCEPTION-STATUS "]"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY "X=" X-E
           STOP RUN.
