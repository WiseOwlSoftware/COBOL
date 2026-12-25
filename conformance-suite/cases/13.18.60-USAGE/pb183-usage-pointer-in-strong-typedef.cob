      *>--- conformance-case
      *> id: pb183-usage-pointer-in-strong-typedef
      *> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
      *>    2002-SR-13.16.58.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb183-usage-pointer-in-weak-typedef: the same
      *> program without the violation. The type declaration has the
      *> STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB183STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W IS TYPEDEF STRONG.
<<        05 WP USAGE POINTER.
          05 WA PIC X(4).
       01 V1 TYPE W.
       01 V2 TYPE W.
       PROCEDURE DIVISION.
       MAIN-P.
           SET WP IN V1 TO NULL
           SET WP IN V2 TO NULL
           DISPLAY "DONE"
           STOP RUN.
