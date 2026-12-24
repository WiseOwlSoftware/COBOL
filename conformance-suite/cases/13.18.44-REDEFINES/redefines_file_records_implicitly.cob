      *>--- conformance-case
      *> id: redefines_file_records_implicitly
      *> rules: [SR-13.18.44.3-3, 2014-SR-13.18.44.2-3,
      *>    2002-SR-13.16.42.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR3: "This clause shall not be specified in
      *> level 1 entries in the file section or in any entry
      *> subordinate to a file description entry that contains a FORMAT
      *> clause."
      *> The control of pb1280-redefines-level-01-file-section: the
      *> same program with the violation removed (the second record of
      *> the file has no REDEFINES clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C038.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1280.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 PIC X(10).
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
