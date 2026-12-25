      *>--- conformance-case
      *> id: g2-qual-linage-counter-two-fds-unqualified
      *> rules: [2002-SR-8.4.1.1.2-6, 2002-SR-8.4.1.1-6,
      *>    2014-SR-8.4.1.1.2-8, SR-8.4.2.2.3-8, 2002-GR-13.16.32.3-7,
      *>    2014-GR-13.18.34.3-7, GR-13.18.34.4-7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the reference and
      *>    the two LINAGE clauses show it"}
      *> control: g2-qual-linage-counter-two-fds-unqualified-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1.2 SR6: "LINAGE-COUNTER shall be qualified if more
      *> than one file description entry containing a LINAGE clause has
      *> been specified in the source element." F1 and F2 both have one,
      *> and the marked line names LINAGE-COUNTER with no file-name. The
      *> control qualifies it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2QL6B1.TXT".
           SELECT F2 ASSIGN TO "G2QL6B2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS 10 LINES.
       01  R1 PIC X(10).
       FD  F2 LINAGE IS 20 LINES.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2.
<<         MOVE LINAGE-COUNTER TO N.
           CLOSE F1 F2.
           DISPLAY "DONE".
           STOP RUN.
