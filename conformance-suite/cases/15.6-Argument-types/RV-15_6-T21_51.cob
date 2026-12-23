      *>--- conformance-case
      *> id: RV-15_6-T21_51
      *> rules: [RV-15.6-T21.51]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The argument types of this row of Table 21. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11L51.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(4) VALUE "aBcD".
       01 N PIC N(4) VALUE N"aBcD".
       01 RA PIC X(4).
       01 RN PIC N(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOWER-CASE(A) TO RA
           MOVE FUNCTION LOWER-CASE(N) TO RN
           DISPLAY RA
           DISPLAY RN
           STOP RUN.
