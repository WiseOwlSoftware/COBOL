      *>--- conformance-case
      *> id: fd-linage-indexed
      *> rules: [2002-SR-13.3.4.2-6, 2014-SR-13.4.4.2-6, SR-13.4.5.3-7,
      *>    1985-SR-X.4.2.3-1, 1985-SR-X.4.2.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: fd-linage-indexed-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR7 (§2014:13.4.4.2 SR6 and §2002:13.3.4.2 SR6
      *> the same): format 2 is the file description entry for a
      *> relative file or an indexed file, and it has no LINAGE clause.
      *> §1985:X.4.2.3 SR1, SR2: format 1, which has the clause, is for a
      *> sequential file, format 2 for a relative or an indexed file.
      *> The file is indexed. Fails if the marked entry is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AFLX0.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "r7aflx0.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F LINAGE IS 20 LINES.
       01  R.
           05  K PIC X(4).
           05  D PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
