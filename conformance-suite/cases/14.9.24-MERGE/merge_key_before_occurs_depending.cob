      *>--- conformance-case
      *> id: merge_key_before_occurs_depending
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of merge-key-group-of-occurs-depending: the key
      *> is the item of fixed length before the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeygc1.dat".
           SELECT F2 ASSIGN TO "mrgkeygc2.dat".
           SELECT FG ASSIGN TO "mrgkeygcg.dat".
           SELECT FS ASSIGN TO "mrgkeygcs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R PIC X(4).
       SD FS RECORD IS VARYING IN SIZE FROM 3 TO 4 CHARACTERS.
       01 FS-R.
          02 FS-K PIC X(2).
          02 FS-G.
             03 FS-E PIC X OCCURS 1 TO 2 TIMES DEPENDING ON N.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
               ON ASCENDING KEY FS-K
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
