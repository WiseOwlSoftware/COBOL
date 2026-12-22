      *>--- conformance-case
      *> id: pb7770_io_control_lone_period
      *> rules: [FMT-12.4.6.2, 2002-FMT-12.3.5.1, 2014-FMT-12.4.5.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7770 - the I-O-CONTROL paragraph written as its
      *> header and a second period with no clause. The 2002 and 2014
      *> formats (§2002:12.3.5.1, §2014:12.4.5.1; pages rendered)
      *> print "I-O-CONTROL. [ [ { same-clause } ... ] . ]": the clauses
      *> have a bracket of their own inside the bracket that holds the
      *> period, and brackets mean the portion "may be explicitly
      *> specified or that portion of the general format may be
      *> omitted" (§2002:5.1.5.1, §2014:5.2.5.1, §2023:5.2.6.2), so
      *> the period may be written and the clauses omitted. 2023's
      *> format (§2023:12.4.6.2) prints two such groups, and this is
      *> one of them written and the other omitted.
      *> Expected: the program compiles and displays its one line.
      *> Why it can fail: the second period refused as unexpected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770LP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770LPF1.dat".
           SELECT F2 ASSIGN TO "PB7770LPF2.dat".
       I-O-CONTROL. .
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "OK".
           STOP RUN.
