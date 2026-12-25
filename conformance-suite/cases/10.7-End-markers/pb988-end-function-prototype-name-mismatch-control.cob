      *>--- conformance-case
      *> id: pb988-end-function-prototype-name-mismatch-control
      *> rules: [SR-10.7.3-9, 2014-SR-10.7.2-9, 2002-SR-10.6.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-function-prototype-name-mismatch:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB988FPK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9.
       PROCEDURE DIVISION RETURNING LK-R.
       END FUNCTION PB988FPK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988QMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB988QMK.
