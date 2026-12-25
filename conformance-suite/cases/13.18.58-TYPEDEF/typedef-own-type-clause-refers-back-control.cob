      *>--- conformance-case
      *> id: typedef-own-type-clause-refers-back-control
      *> rules: [SR-13.18.58.3-2, 2014-SR-13.18.58.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of typedef-own-type-clause-refers-back: the same
      *> program, and U is described without T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDOWNTYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF TYPE U.
       01  U TYPEDEF PIC X.
       01  R PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
