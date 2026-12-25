      *>--- conformance-case
      *> id: pb1238-fd-linage-relative
      *> rules: [2002-SR-13.3.4.2-6, 2014-SR-13.4.4.2-6, SR-13.4.5.3-7,
      *>    SR-13.4.5.3-5, 2014-FMT-13.4.4.1, 2014-SR-13.4.4.2-4,
      *>    2002-SR-13.3.4.2-4, 1985-SR-X.4.2.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1238-fd-linage-relative-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> A LINAGE CLAUSE ON A RELATIVE FILE'S DESCRIPTION ENTRY (kb/Work PB1238, PB865).
      *> ISO/IEC 1989:2023 §2023:13.4.5.3 SR7: "Format 2 is the file description entry for a
      *> relative file or an indexed file", and the rendered §2023:13.4.5.2 Format 2 prints only
      *> IS EXTERNAL, IS GLOBAL, BLOCK CONTAINS and the record-clause — no linage-clause.
      *> §1985:X.4.2.3 SR2 has the same rule and its format 2 no clause either.
      *> Until PB1238 the clause bound a logical page no relative connector ever drives,
      *> so LINAGE-COUNTER never moved; now COBOL2604 refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238NL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1238nl.dat" ORGANIZATION RELATIVE.
       DATA DIVISION.
       FILE SECTION.
<<     FD F LINAGE IS 20 LINES.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
