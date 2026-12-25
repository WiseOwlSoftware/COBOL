      *>--- conformance-case
      *> id: 2002-SR-7_1-p2-falsepath-indicator-control
      *> rules: [2002-SR-7.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-7_1-p2-falsepath-indicator-flagged: the
      *> line of the false path has a space in the indicator area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPINDC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
<<         DISPLAY "BAD".
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
