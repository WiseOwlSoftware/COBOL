      *>--- conformance-case
      *> id: 2014-SR-11_5_2-1-3-control
      *> rules: [2014-SR-11.5.2-1, 2002-SR-11.4.2-1, SR-11.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_5_2-1-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G1152FK AS "G1152FX".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R
           GOBACK.
       END FUNCTION G1152FK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1152FMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G1152FMK.
