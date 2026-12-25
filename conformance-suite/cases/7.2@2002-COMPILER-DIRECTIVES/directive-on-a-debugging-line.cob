      *>--- conformance-case
      *> id: directive-on-a-debugging-line
      *> rules: [2002-SR-7.2.2-8]
      *> flag: {kind: syntax, at: [2002]}
      *> control: debugging_line_without_a_directive
      *> source-format: fixed
      *>---
      *> §2002:7.2.2 SR8: a compiler directive may be specified anywhere
      *> except, d), "on a debugging line". The marked line is a
      *> debugging line, and a directive stands on it.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRDEB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-P.
<<    D>>DEFINE X AS 1
           DISPLAY "END".
           STOP RUN.
