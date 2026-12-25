      *>--- conformance-case
      *> id: standard_decimal_operations_round_to_34_digits
      *> rules: [GR-8.8.1.5.3-p1, 2014-GR-8.8.1.5.2-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.5.3, §2014:8.8.1.5.2: addition, subtraction,
      *> multiplication and division are the operations of ISO/IEC
      *> 60559, whose result has 34 digits. No result here is halfway
      *> between two such values.
      *> ADD: 10**33 + 0.6 has 35 digits and becomes 10**33 + 1.
      *> SUBTRACT: 10**33 + 5 - 0.4 becomes 10**33 + 5.
      *> MULTIPLY: (10**31 - 1) squared is 10**62 - 2 * 10**31 + 1,
      *> of 62 digits: the 1 is lost.
      *> DIVIDE: 1 / 3 is 34 digits 3, three times that is 34 digits
      *> 9, and 1 less that is 10**-34.
      *> PLUS and MINUS: the unary operators keep and invert the
      *> sign.
      *> Exact arithmetic gives 0.6, 4.6, 1.0 and 0.0 in the first
      *> four lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDROUND.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC 9(31) VALUE 1000000000000000000000000000000.
       01  N PIC 9(31) VALUE 9999999999999999999999999999999.
       01  A PIC S99 VALUE -12.
       01  R PIC -99.9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = T * 1000 + 0.6 - T * 1000
           DISPLAY "ADD      " R
           COMPUTE R = T * 1000 + 5 - 0.4 - T * 1000
           DISPLAY "SUBTRACT " R
           COMPUTE R = N * N - (N - 1) * T * 10
           DISPLAY "MULTIPLY " R
           COMPUTE R = (1 - 1 / 3 * 3) * T * 10000
           DISPLAY "DIVIDE   " R
           COMPUTE R = + A
           DISPLAY "PLUS     " R
           COMPUTE R = - A
           DISPLAY "MINUS    " R
           STOP RUN.
