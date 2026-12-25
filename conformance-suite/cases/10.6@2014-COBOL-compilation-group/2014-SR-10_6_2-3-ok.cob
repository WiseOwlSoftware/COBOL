      *>--- conformance-case
      *> id: 2014-SR-10_6_2-3-ok
      *> rules: [2002-SR-10.5.2-3, 2014-SR-10.6.2-3, SR-10.6.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_6_2-3: the same program, in which the
      *> formal parameters of the two units are the same.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G162PK AS "G162XK" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
       END FUNCTION G162PK.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G162DK AS "G162XK".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
           MOVE 1 TO L-R
           GOBACK.
       END FUNCTION G162DK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINPK.
