      *>--- conformance-case
      *> id: debugging_line_without_a_directive
      *> rules: [2002-SR-7.2.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:7.2.2 SR8: a compiler directive may be specified anywhere
      *> except, d), "on a debugging line". The marked line is a
      *> debugging line that holds a statement; with DEBUGGING MODE it
      *> is compiled.
      *> The control of directive-on-a-debugging-line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRDEB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-P.
<<    D    DISPLAY "DEBUG".
           DISPLAY "END".
           STOP RUN.
