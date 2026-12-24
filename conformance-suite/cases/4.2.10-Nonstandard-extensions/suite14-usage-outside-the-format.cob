      *>--- conformance-case
      *> id: suite14-usage-outside-the-format
      *> rules: [GR-4.2.10-3, 2014-GR-3.2.9-3, 2002-GR-3.1.8-3]
      *> flag: {kind: nonstandard, at: {from: 2002}}
      *> control: suite14_usage_of_the_format
      *> source-format: fixed
      *>---
      *> §2014:3.2.9 GR3: "An implementation shall provide a warning
      *> mechanism that optionally can be invoked by the user at
      *> compile time to indicate use of a nonstandard extension in a
      *> compilation group. This warning mechanism shall flag only
      *> extensions that are syntactically distinguishable." (The
      *> mechanism is in §2002:3.1.8 and §2023:4.2.10 too; the limit of
      *> the second sentence is in §2023:4.2.10, and §2002:3.1.8 only
      *> frees the implementation from flagging anything else.)
      *> USAGE COMP-5 is in no format of the USAGE clause of any
      *> edition, and no user-defined word can stand in its place. So a
      *> compiler that accepts it has a nonstandard extension, which
      *> its mechanism has to indicate. A compiler that does not have
      *> the extension has to indicate the entry as a violation of the
      *> general format (§2014:3.2.1; §2002:3.1.1; §2023:4.2.2). In
      *> both cases there is a diagnostic at the entry; only silence is
      *> wrong. The control is the same program with USAGE DISPLAY.
      *> What stays out of reach. For a compiler without the extension
      *> the diagnostic shows §2014:3.2.1 only. No portable program
      *> shows a standard element with a second, nonstandard behavior
      *> and the mechanism that selects it, which is the implementor's;
      *> nor which reserved words an implementation adds; nor what its
      *> documentation says. The words of the diagnostic are not
      *> judged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EXTFL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC 9(4) USAGE COMP-5.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO X
           IF X = 1
               DISPLAY "ONE"
           ELSE
               DISPLAY "?"
           END-IF
           STOP RUN.
