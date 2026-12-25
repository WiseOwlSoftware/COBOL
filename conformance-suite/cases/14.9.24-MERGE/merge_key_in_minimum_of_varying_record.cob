      *>--- conformance-case
      *> id: merge_key_in_minimum_of_varying_record
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of merge-key-beyond-minimum-of-varying-record:
      *> the keys FS-K and FS-J are in the first two characters, the
      *> minimum record size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYMC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeymc1.dat".
           SELECT F2 ASSIGN TO "mrgkeymc2.dat".
           SELECT FG ASSIGN TO "mrgkeymcg.dat".
           SELECT FS ASSIGN TO "mrgkeymcs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R PIC X(4).
       SD FS RECORD IS VARYING IN SIZE FROM 2 TO 4 CHARACTERS.
       01 FS-R.
          02 FS-K PIC 9.
          02 FS-J PIC 9.
          02 FS-V PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS ON ASCENDING KEY FS-K DESCENDING KEY FS-J
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
