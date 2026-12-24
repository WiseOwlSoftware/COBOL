      *>--- conformance-case
      *> id: GR-8_8_4_2_4-p4
      *> rules: [GR-8.8.4.2.4-p4]
      *> accept: {from: 2023}
      *> requires: [A.3-1, A.3-3, A.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.4. An operand that needs the conversion before
      *> the comparison. An output test: the program must translate and
      *> run at 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDCMP.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF ONE = 1.00000000000000000000000000000000050E0
               DISPLAY "TIE=EQ"
           ELSE
               DISPLAY "TIE=NE"
           END-IF.
           IF 1.00000000000000000000000000000000001E0 = ONE
               DISPLAY "LOW=EQ"
           ELSE
               DISPLAY "LOW=NE"
           END-IF.
           STOP RUN.
