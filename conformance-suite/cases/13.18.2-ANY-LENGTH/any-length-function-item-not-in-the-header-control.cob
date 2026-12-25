      *>--- conformance-case
      *> id: any-length-function-item-not-in-the-header-control
      *> rules: [2002-SR-13.16.2.2-3, 2014-SR-13.18.2.2-4,
      *>    SR-13.18.2.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of any-length-function-item-not-in-the-header: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ALFNREFCF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  K PIC X.
       01  L PIC X.
       01  R PIC X.
       PROCEDURE DIVISION USING K RETURNING R.
       MAIN-F.
           MOVE "A" TO R
           GOBACK.
       END FUNCTION ALFNREFCF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALFNREFC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ALFNREFC.
