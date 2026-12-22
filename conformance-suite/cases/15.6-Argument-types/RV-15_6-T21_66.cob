      *>--- conformance-case
      *> id: RV-15_6-T21_66
      *> rules: [RV-15.6-T21.66]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The argument types of this row of Table 21. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11L66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 N1 PIC N(3) VALUE N"ABC".
       01 N2 PIC N(3) VALUE N"ABD".
       01 G.
          05 T OCCURS 9 INDEXED BY IX PIC X.
       01 I1 USAGE INDEX.
       01 I2 USAGE INDEX.
       01 E PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 3
           SET I1 TO IX
           SET IX TO 7
           SET I2 TO IX
           MOVE FUNCTION ORD-MIN(A1 A2) TO E
           DISPLAY "A=" E
           MOVE FUNCTION ORD-MIN(N1 N2) TO E
           DISPLAY "N=" E
           MOVE FUNCTION ORD-MIN(I1 I2) TO E
           DISPLAY "I=" E
           STOP RUN.
