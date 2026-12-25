      *>--- conformance-case
      *> id: 2002-SR-7_1-p2-falsepath-directive-control
      *> rules: [2002-SR-7.1-p2, 2014-SR-7.2-p2, SR-7.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-7_1-p2-falsepath-directive-flagged: the
      *> DEFINE directive of the false path names a compilation variable
      *> (§2002:7.2.9.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPDIRC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
<<     >>DEFINE Y AS 1
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
