      *>--- conformance-case
      *> id: GR-8_8_1_5_3-p1
      *> rules: [GR-8.8.1.5.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.1.5.3. Unary plus, and a 62-digit product rounded to
      *> 34 digits. An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDOPS.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE -12.
       01 N31 PIC 9(31) VALUE 9999999999999999999999999999999.
       01 R PIC -9999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = + A.
           DISPLAY "PLUS " R.
           COMPUTE R = - (+ A).
           DISPLAY "MINUS" R.
      *> 10**62 - 2 * 10**31 + 1 has 62 digits: the product is rounded
      *> to 34 digits, 9.99...98 (30 nines) E+61, so the 1 is lost
           COMPUTE R = N31 * N31
               - 9.999999999999999999999999999998E+61.
           DISPLAY "MULT " R.
           STOP RUN.
