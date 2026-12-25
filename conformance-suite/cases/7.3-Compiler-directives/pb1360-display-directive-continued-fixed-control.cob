      *>--- conformance-case
      *> id: pb1360-display-directive-continued-fixed-control
      *> rules: [SR-7.3.12.3-1, SR-7.3.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb1360-display-directive-continued-fixed:
      *> the directive stands on one line. The control marks a line of a
      *> literal continued by the fixed continuation indicator, which
      *> the test uses too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DISPLK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DISPLAY "AAAA" "BBB"
       >>DISPLAY 2 * 3
       >>DISPLAY 1 + 1
           DISPLAY "DONE                                                
<<    -    "Z"
           STOP RUN.
