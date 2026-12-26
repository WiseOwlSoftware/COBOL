      *>--- conformance-case
      *> id: type-same-as-two-levels-below-control
      *> rules: [2002-SR-13.16.55.2-1, 2014-SR-13.18.57.2-1,
      *>    SR-13.18.57.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of type-same-as-two-levels-below: T-B is described
      *> SAME AS the elementary item P, which has nothing to do with
      *> the type T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310TSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC X.
       01  T TYPEDEF.
           05  T-A PIC X.
           05  T-G.
               10  T-B SAME AS P.
       01  R.
           05  X TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO R.
           DISPLAY "[" T-A OF X "]".
           STOP RUN.
