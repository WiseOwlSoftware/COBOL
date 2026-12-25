      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-3
      *> rules: [2014-SR-13.18.44.2-3, SR-13.18.44.3-3,
      *>    2002-SR-13.16.42.2-3, 1985-SR-VI.5.10.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_sort_file_records_implicitly
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR3: "This clause shall not be specified in
      *> level 1 entries in the file section" (§2014:13.18.44.2 SR3,
      *> §2002:13.16.42.2 SR3, §1985:VI.5.10.3 SR3). The entry is a
      *> record of a sort-merge file description entry, which is in the
      *> file section too.
      *> Fails if the compiler looks at the records of FD entries only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 SR PIC X(4).
<<     01 SR2 REDEFINES SR PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
