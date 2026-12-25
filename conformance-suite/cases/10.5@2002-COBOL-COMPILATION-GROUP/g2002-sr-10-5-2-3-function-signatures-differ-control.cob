      *>--- conformance-case
      *> id: g2002-sr-10-5-2-3-function-signatures-differ-control
      *> rules: [2002-SR-10.5.2-3, 2014-SR-10.6.2-3, 2014-SR-13.7.2-2,
      *>    SR-10.6.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-sr-10-5-2-3-function-signatures-differ:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FN02K IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION G2FN02K.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FN02K.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE "A" TO R.
           GOBACK.
       END FUNCTION G2FN02K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FN02MK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2FN02MK.
