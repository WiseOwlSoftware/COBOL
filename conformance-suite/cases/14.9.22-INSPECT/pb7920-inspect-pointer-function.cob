      *>--- conformance-case
      *> id: pb7920-inspect-pointer-function
      *> rules: [SR-14.9.22.3-1, 2002-SR-14.8.21.2-1]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.22.3 SR1 (§2002:14.8.21.2 SR1): identifier-1
      *> references an alphanumeric or national group item or an
      *> elementary item of usage display or national. The item
      *> the function returns is of usage pointer.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7920FI.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE POINTER.
       PROCEDURE DIVISION RETURNING R.
           SET R TO NULL
           GOBACK.
       END FUNCTION PB7920FI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920PI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7920FI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT FUNCTION PB7920FI TALLYING N FOR CHARACTERS
           DISPLAY N
           STOP RUN.
       END PROGRAM PB7920PI.
