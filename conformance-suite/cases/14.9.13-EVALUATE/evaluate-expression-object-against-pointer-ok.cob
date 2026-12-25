      *>--- conformance-case
      *> id: evaluate-expression-object-against-pointer-ok
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of evaluate-expression-object-against-pointer: the
      *> same program with the violation removed.
       PROGRAM-ID. K6EVPT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 M PIC 9 VALUE 4.
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE M WHEN N + 1
                DISPLAY "HIT"
             WHEN OTHER
                DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
