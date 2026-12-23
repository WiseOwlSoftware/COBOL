      *>--- conformance-case
      *> id: RV-15_6-T21_81
      *> rules: [RV-15.6-T21.81]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The argument types of this row of Table 21. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11L81.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(4) VALUE "aBcD".
       01 Z PIC A VALUE "a".
       01 Q PIC A VALUE "z".
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION SUBSTITUTE(A Z Q) TO R
           DISPLAY R
           STOP RUN.
