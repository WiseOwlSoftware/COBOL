      *>--- conformance-case
      *> id: exponentiation_operand_1_is_the_base
      *> rules: [GR-8.8.1.5.4-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.1.5.4: "For exponentiation, the operands and
      *> operator are: operand-1 ** operand-2." The rules after it make
      *> operand-1 the factor and operand-2 the number of factors, so
      *> the operand before the operator is the base: 2 ** 3 is (2 * 2)
      *> * 2 = 8 and 3 ** 2 is 3 * 3 = 9; 10 ** 4 is 10000 and 4 ** 1
      *> is 4; 7 ** 0 is 1; 0.5 ** 2 is 0.25; (- 3) ** 3 is -27.
      *> Fails if the operands change places, or an operand is taken
      *> with another value or sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BEXP.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(2) VALUE 2.
       01  B PIC 9(2) VALUE 3.
       01  Z PIC 9 VALUE 0.
       01  H PIC 9V9 VALUE 0.5.
       01  R PIC S9(5)V9(3).
       01  E PIC -(5)9.999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A ** B
           PERFORM SHOW-P
           COMPUTE R = B ** A
           PERFORM SHOW-P
           COMPUTE R = 10 ** 4
           PERFORM SHOW-P
           COMPUTE R = 4 ** 1
           PERFORM SHOW-P
           COMPUTE R = 7 ** Z
           PERFORM SHOW-P
           COMPUTE R = H ** A
           PERFORM SHOW-P
           COMPUTE R = (- B) ** B
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE R TO E
           DISPLAY E.
