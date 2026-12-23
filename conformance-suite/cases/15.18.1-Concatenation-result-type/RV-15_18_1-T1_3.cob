      *>--- conformance-case
      *> id: RV-15_18_1-T1_3
      *> rules: [RV-15.18.1-T1.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.18.1. Table 16 refuses the move the function type
      *> gives. An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11T13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(2) VALUE B"10".
       01 B2 PIC 1(2) VALUE B"01".
       01 RA PIC A(4).
       PROCEDURE DIVISION.
      *> An alphanumeric result moves to an alphabetic receiver
      *> (Table 16); a boolean result would not.
           MOVE FUNCTION CONCAT(B1 B2) TO RA
           DISPLAY "BOOL=" RA
           STOP RUN.
