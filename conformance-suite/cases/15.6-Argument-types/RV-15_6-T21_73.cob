      *>--- conformance-case
      *> id: RV-15_6-T21_73
      *> rules: [RV-15.6-T21.73]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The argument types of this row of Table 21. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11L73.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC N(6) VALUE N"130509".
       01 E PIC ZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME(N"hhmmss" T)
               TO E
           DISPLAY E
           STOP RUN.
