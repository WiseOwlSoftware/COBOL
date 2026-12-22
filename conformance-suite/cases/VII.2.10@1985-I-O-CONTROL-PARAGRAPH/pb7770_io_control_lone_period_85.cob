      *>--- conformance-case
      *> id: pb7770_io_control_lone_period_85
      *> rules: [1985-FMT-VII.2.10.2, 1985-FMT-VIII.2.6.2, 1985-FMT-IX.2.8.2, 1985-FMT-XI.2.4.2,
      *>     1985-FMT-XIII.2.4.2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7770 - the I-O-CONTROL paragraph written as its
      *> header and a second period with no clause. §1985:VII.2.10.2
      *> (page VII-15 rendered; VIII.2.6.2, IX.2.8.2, XI.2.4.2 and
      *> XIII.2.4.2 the same shape) prints one bracket holding the
      *> RERUN, SAME and MULTIPLE FILE clauses, EACH in a bracket of
      *> its own, and the period. §1985:IV.2.1.4: "When brackets, [ ] , enclose a portion
      *> of a general format, one of the options contained within the
      *> brackets may be explicitly specified or that portion of the
      *> general format may be omitted." So the clauses may be omitted
      *> and the period written, "as shown in formats"
      *> (§1985:IV.4.2.1 rule 3). The glossary's "Entry" (a set of
      *> consecutive clauses terminated by a separator period) is no
      *> rule against it: the definitions "do not include detailed
      *> syntactical rules" (§1985:III.1).
      *> Expected: the program compiles and displays its one line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770L5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770L5F1.dat".
           SELECT F2 ASSIGN TO "PB7770L5F2.dat".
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
