      *>--- conformance-case
      *> id: define-name-is-the-directive-word-parameter-control
      *> rules: [2002-SR-7.2.2-7, 2014-SR-7.3.2-7, SR-7.3.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of define-name-is-the-directive-word-parameter:
      *> PARAMETER-1 is no compiler-directive word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFPARMC.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE PARAMETER-1 AS 1
           DISPLAY "OK"
           STOP RUN.
