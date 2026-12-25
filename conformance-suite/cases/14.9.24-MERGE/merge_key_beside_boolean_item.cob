      *>--- conformance-case
      *> id: merge_key_beside_boolean_item
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of merge-key-of-class-boolean: the key is the
      *> alphanumeric item of the same record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYBC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeybc1.dat".
           SELECT F2 ASSIGN TO "mrgkeybc2.dat".
           SELECT FG ASSIGN TO "mrgkeybcg.dat".
           SELECT FS ASSIGN TO "mrgkeybcs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R PIC X(4).
       SD FS.
       01 FS-R.
          02 FS-K PIC X(3).
          02 FS-B PIC 1 USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
               ON ASCENDING KEY FS-K
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
