      *>--- conformance-case
      *> id: RV-15_18_1-T1_4
      *> rules: [RV-15.18.1-T1.4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.18.1. Table 16 refuses the move the function type
      *> gives. An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11T14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 99 VALUE 12.
       01 D2 PIC 99 VALUE 34.
       01 RA PIC A(4).
       PROCEDURE DIVISION.
      *> An alphanumeric result moves to an alphabetic receiver
      *> (Table 16); a numeric integer result would not.
           MOVE FUNCTION CONCAT(D1 D2) TO RA
           DISPLAY "NUM=" RA
           STOP RUN.
