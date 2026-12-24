      *>--- conformance-case
      *> id: RV-15_6-T21_47
      *> rules: [RV-15.6-T21.47]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The argument types of this row of Table 21. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11L47.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NT PIC N(6) VALUE N"130509".
       01 XT PIC X(6) VALUE "130509".
       PROCEDURE DIVISION.
           IF FUNCTION LOCALE-TIME(NT FR)
              = FUNCTION LOCALE-TIME(XT FR)
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
