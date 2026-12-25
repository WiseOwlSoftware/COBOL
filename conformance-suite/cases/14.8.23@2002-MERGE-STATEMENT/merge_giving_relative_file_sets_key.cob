      *>--- conformance-case
      *> id: merge_giving_relative_file_sets_key
      *> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12,
      *>    GR-14.9.24.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR12 b) (§2014:14.9.23.3 GR12,
      *> §2023:14.9.24.4 GR12): "For a relative file, the relative
      *> key data item for the first record returned has the value 1;
      *> for the second record returned, the value 2; etc. After
      *> execution of the MERGE statement, the content of the
      *> relative key data item indicates the last record returned to
      *> the file."
      *> RK is 7 before and 3 after the MERGE of three records;
      *> record 2 of the file is the second in the order of the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGRELK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgrelk1.dat".
           SELECT F2 ASSIGN TO "mrgrelk2.dat".
           SELECT FG ASSIGN TO "mrgrelkg.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
           SELECT FR ASSIGN TO "mrgrelkg.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RN.
           SELECT FS ASSIGN TO "mrgrelks.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R PIC X(4).
       FD FR.
       01 FR-R PIC X(4).
       SD FS.
       01 FS-R.
          02 FS-K PIC 9.
          02 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 7.
       01 RN PIC 9(4).
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           MOVE "1ONE" TO F1-R
           WRITE F1-R
           MOVE "3TRE" TO F1-R
           WRITE F1-R
           MOVE "2TWO" TO F2-R
           WRITE F2-R
           CLOSE F1 F2
           MERGE FS ON ASCENDING KEY FS-K USING F1 F2 GIVING FG
           MOVE RK TO E
           DISPLAY "KEY" E
           OPEN INPUT FR
           MOVE 2 TO RN
           READ FR
               INVALID KEY DISPLAY "NO RECORD 2"
               NOT INVALID KEY DISPLAY "RECORD 2 " FR-R
           END-READ
           CLOSE FR
           STOP RUN.
