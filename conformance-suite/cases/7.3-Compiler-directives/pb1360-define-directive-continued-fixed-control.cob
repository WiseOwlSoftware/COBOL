      *>--- conformance-case
      *> id: pb1360-define-directive-continued-fixed-control
      *> rules: [SR-7.3.3-1, 2014-SR-7.3.2-1, 2002-SR-7.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1360-define-directive-continued-fixed:
      *> the directive stands on one line. The control marks a line of a
      *> literal continued by the fixed continuation indicator, which
      *> the test uses too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLINEK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST"
       >>DEFINE XX AS "ABCD"
           DISPLAY "LITERAL                                             
<<    -    "Z"
       >>IF XX = "ABCD"
           DISPLAY "SECOND"
       >>END-IF
           STOP RUN.
