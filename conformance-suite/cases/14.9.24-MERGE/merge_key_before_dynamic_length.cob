      *>--- conformance-case
      *> id: merge_key_before_dynamic_length
      *> rules: [2014-SR-14.9.23.2-4, SR-14.9.24.3-4]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of merge-key-of-dynamic-length: the key is the
      *> item of fixed length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeydc1.dat".
           SELECT F2 ASSIGN TO "mrgkeydc2.dat".
           SELECT FG ASSIGN TO "mrgkeydcg.dat".
           SELECT FS ASSIGN TO "mrgkeydcs.tmp".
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
          02 FS-K PIC X(2).
          02 FS-D PIC X DYNAMIC LENGTH LIMIT 2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
               ON ASCENDING KEY FS-K
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
