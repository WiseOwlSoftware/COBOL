      *>--- conformance-case
      *> id: pb988-end-function-name-mismatch-control
      *> rules: [SR-10.7.3-7, 2014-SR-10.7.2-7, 2002-SR-10.6.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-function-name-mismatch:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB988FK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9.
       PROCEDURE DIVISION RETURNING LK-R.
       FMAIN.
           MOVE 7 TO LK-R.
           GOBACK.
       END FUNCTION PB988FK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988FMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB988FMK.
