      *>--- conformance-case
      *> id: pb7834-program-literal-numeric-control
      *> rules: [2002-SR-12.2.7.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of pb7834-program-literal-numeric:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834P1K AS "12".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB7834P1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834M1K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7834P1K AS "12".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7834M1K.
