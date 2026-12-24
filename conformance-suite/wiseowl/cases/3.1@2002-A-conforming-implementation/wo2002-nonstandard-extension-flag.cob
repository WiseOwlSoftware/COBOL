      *>--- conformance-case
      *> id: wo2002-nonstandard-extension-flag
      *> rules: [2002-GR-3.1.8-3, 2014-GR-3.2.9-3, 2002-GR-3.1.8-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.1.8: an implementation that provides a nonstandard extension
      *> shall provide a warning mechanism, optionally invoked at compile
      *> time, that indicates its use. USAGE COMP-5 is one of WiseOwl COBOL's
      *> extensions; with the flag-extensions option it draws COBOL2894. The
      *> program's output is the same with or without the option. That
      *> COMP-5 is an extension here, the option and the code are WiseOwl
      *> COBOL's, so this test is; the portable half of the rule, a
      *> diagnostic at the entry from any compiler, is the suite's
      *> suite14-usage-outside-the-format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6EXTFL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE COMP-5 PIC 9(4).
       PROCEDURE DIVISION.
           MOVE 1 TO X
           DISPLAY "OK"
           STOP RUN.
