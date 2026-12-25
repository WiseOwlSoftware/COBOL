      *>--- conformance-case
      *> id: merge_key_in_its_record
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of merge-key-in-another-record: the key FS-K is
      *> described in the record of FS (§2023:14.9.24.3 SR4 a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeywc1.dat".
           SELECT F2 ASSIGN TO "mrgkeywc2.dat".
           SELECT FG ASSIGN TO "mrgkeywcg.dat".
           SELECT FS ASSIGN TO "mrgkeywcs.tmp".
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
          02 FS-K PIC 9(2).
          02 FS-V PIC X(2).
       WORKING-STORAGE SECTION.
       01 WK PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
               ON ASCENDING KEY FS-K
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
