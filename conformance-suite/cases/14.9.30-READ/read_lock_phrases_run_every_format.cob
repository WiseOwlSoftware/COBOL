*>--- conformance-case
*> id: read_lock_phrases_run_every_format
*> rules: [FMT-14.9.30.2, GR-14.9.30.4-9, GR-14.9.30.4-22, GR-14.9.30.4-1, GR-14.9.30.4-12,
*>    2002-GR-14.8.29.3-11, 2014-GR-14.9.29.3-12, 2002-GR-14.8.29.3-7,
*>    2002-GR-14.8.29.3-8]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-39, A.4.7]
*> source-format: free
*>---
*> Each file has one record in a block: a record can be locked
*> because it is in the block of a locked one (§2023:9.1.16, NOTE).
      *> 14.9.30.2 Formats 1 and 2, each bracket's alternatives on a manual-lock file. G holds the lock on record 2, so
      *> F: READ NEXT => 51 (GR9, GR10); RETRY 1 TIMES => 51; ADVANCING ON LOCK => record 3 (GR22);
      *> PREVIOUS IGNORING LOCK => record 2 (GR12); random WITH LOCK => 51, INVALID KEY not taken; after G gives the lock
      *> up with WITH NO LOCK (GR11 b), WITH LOCK => record 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. READLKF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "readlkf.dat" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY K
               LOCK MODE MANUAL SHARING WITH ALL OTHER FILE STATUS FS.
           SELECT G ASSIGN TO "readlkf.dat" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY J
               LOCK MODE MANUAL SHARING WITH ALL OTHER FILE STATUS GS.
       DATA DIVISION.
       FILE SECTION.
       FD F BLOCK CONTAINS 1 RECORDS.
       01 FR PIC X(2).
       FD G BLOCK CONTAINS 1 RECORDS.
       01 GR PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 K PIC 99.
       01 J PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
               MOVE K TO FR WRITE FR
           END-PERFORM
           CLOSE F
           OPEN I-O F G
           MOVE 2 TO J READ G WITH LOCK DISPLAY "G " GS
           MOVE 1 TO K READ F DISPLAY "1 " FS " " FR
           READ F NEXT AT END DISPLAY "AT-END" END-READ DISPLAY "2 " FS
           READ F NEXT RECORD RETRY 1 TIMES DISPLAY "3 " FS
           READ F NEXT RECORD ADVANCING ON LOCK DISPLAY "4 " FS " " FR
           READ F PREVIOUS RECORD IGNORING LOCK DISPLAY "5 " FS " " FR
           MOVE 2 TO K
           READ F RECORD WITH LOCK INVALID KEY DISPLAY "INVALID" NOT INVALID KEY DISPLAY "FOUND" END-READ
           DISPLAY "6 " FS
           READ G WITH NO LOCK DISPLAY "G " GS
           READ F WITH LOCK DISPLAY "7 " FS " " FR
           CLOSE F G
           STOP RUN.
