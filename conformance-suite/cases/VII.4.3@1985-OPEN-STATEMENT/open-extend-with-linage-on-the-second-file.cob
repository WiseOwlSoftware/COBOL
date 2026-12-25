      *>--- conformance-case
      *> id: open-extend-with-linage-on-the-second-file
      *> rules: [2002-SR-14.8.26.2-2, 2014-SR-14.9.26.2-2,
      *>    SR-14.9.27.3-2, 1985-SR-VII.4.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: open-extend-with-linage-on-the-second-file-control
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.3 SR3: "The EXTEND phrase must only be used for
      *> files for which the LINAGE clause has not been specified."
      *> (§2023:14.9.27.3 SR2, §2014:14.9.26.2 SR2 and §2002:14.8.26.2
      *> SR2 the same.) F1 has no LINAGE clause, F2 has one. A compiler
      *> that checks the first file-name alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609OEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m609oel1.dat".
           SELECT F2 ASSIGN TO "m609oel2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2 LINAGE IS 10 LINES.
       01  R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         OPEN EXTEND F1 F2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           STOP RUN.
