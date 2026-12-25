      *>--- conformance-case
      *> id: 1985-GR-VIII_1_3_1-p1-use-85
      *> rules: [1985-GR-VIII.1.2-p1, 1985-GR-VIII.1.2-p2, 1985-GR-VIII.1.3.1-p1, 1985-GR-VIII.1.3.1-p2, 1985-GR-VIII.1.3.3-p1, 1985-GR-VIII.1.3.4-p1, 1985-GR-VIII.1.3.4-p2, 1985-GR-VIII.1.3.4-p5, 1985-GR-VIII.1.3.5-p1, 1985-GR-VIII.1.3.5-p3, 1985-GR-VIII.1.3.6-p1, 1985-GR-VIII.2.4.1-p1,
      *>     1985-GR-VIII.1.3.5-3, 1985-FMT-VIII.4.3.2]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_1_3_1-p1: every observation is made before the
      *> one critical status of the run, a READ NEXT after the at end condition (status 46), whose USE
      *> procedure displays the status and ends the run unit with STOP RUN, so §1985:VIII.1.3.4 p3
      *> ("the implementor determines what action is taken after the execution of any applicable USE
      *> AFTER STANDARD EXCEPTION procedure") has nothing to decide.
      *> The tenth record is the one addressed by relative record number 10 (§1985:VIII.1.3.1 p2);
      *> an invalid key condition leaves the file unaffected (§1985:VIII.1.3.5 p1) and, with an
      *> INVALID KEY phrase, runs no USE procedure (§1985:VIII.1.3.5 p3); the at end condition
      *> comes from READ (§1985:VIII.1.3.6 p1); the file position indicator is set by START and READ
      *> (§1985:VIII.1.3.3 p1); the I-O status is set before any USE procedure runs (§1985:VIII.1.3.4 p1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCONU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "S13RELCONU.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
           SELECT OPTIONAL OFILE ASSIGN TO "S13NOSUCHRELU.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-OSTAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       FD  OFILE
           LABEL RECORDS ARE STANDARD.
       01  OREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY   PIC 9(4).
       01  WS-STAT  PIC XX.
       01  WS-OSTAT PIC XX.
       01  WS-USE   PIC 9 VALUE 0.
       01  WS-OUSE  PIC 9 VALUE 0.
       01  WS-USE-E PIC X.
       01  WS-KEY-E PIC ZZZ9.
       01  WS-OUSE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RFILE.
       R-PARA.
           ADD 1 TO WS-USE.
           DISPLAY "USE RFILE STATUS " WS-STAT.
           IF WS-STAT = "46" STOP RUN.
       O-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OFILE.
       O-PARA.
           ADD 1 TO WS-OUSE.
           DISPLAY "USE OFILE STATUS " WS-OSTAT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE 10 TO WS-KEY. MOVE "TEN" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W10".
           MOVE 3 TO WS-KEY. MOVE "THREE" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W3".
           CLOSE RFILE.
           OPEN I-O RFILE.
           MOVE 10 TO WS-KEY. MOVE SPACES TO RREC.
           READ RFILE INVALID KEY DISPLAY "WRONG IK R10"
               NOT INVALID KEY DISPLAY "R10 NOT-IK " RREC " " WS-STAT
           END-READ.
           MOVE 5 TO WS-KEY. MOVE "KEEP" TO RREC.
           READ RFILE INVALID KEY DISPLAY "R5 IK " WS-STAT
               NOT INVALID KEY DISPLAY "WRONG NOT-IK R5"
           END-READ.
           MOVE 10 TO WS-KEY. MOVE "DUP" TO RREC.
           WRITE RREC NOT INVALID KEY DISPLAY "WRONG NOT-IK W10"
           END-WRITE.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "AFTER DUP WRITE " WS-STAT " USE=" WS-USE-E.
           MOVE 5 TO WS-KEY. MOVE "FIVE" TO RREC.
           REWRITE RREC INVALID KEY DISPLAY "RW5 IK " WS-STAT.
           DELETE RFILE INVALID KEY DISPLAY "DEL5 IK " WS-STAT.
           MOVE 99 TO WS-KEY.
           START RFILE KEY IS GREATER THAN WS-KEY
               INVALID KEY DISPLAY "START99 IK " WS-STAT.
           MOVE 10 TO WS-KEY.
           READ RFILE INVALID KEY DISPLAY "BAD".
           DISPLAY "R10 UNAFFECTED " RREC.
           MOVE 1 TO WS-KEY.
           START RFILE KEY IS NOT LESS THAN WS-KEY
               INVALID KEY DISPLAY "BAD START".
           READ RFILE NEXT AT END DISPLAY "BAD END".
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT1 " RREC " KEY " WS-KEY-E.
           MOVE 7 TO WS-KEY. MOVE "SEVEN" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W7".
           MOVE 10 TO WS-KEY. MOVE "TEN-B" TO RREC.
           REWRITE RREC INVALID KEY DISPLAY "BAD RW10".
           READ RFILE NEXT AT END DISPLAY "BAD END2".
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT2 " RREC " KEY " WS-KEY-E.
           READ RFILE NEXT AT END DISPLAY "NEXT3 AT END " WS-STAT.
           READ RFILE NEXT AT END DISPLAY "NEXT3 AT END " WS-STAT.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "USE COUNT AFTER SUCCESSES " WS-USE-E.
           OPEN INPUT OFILE.
           MOVE WS-OUSE TO WS-OUSE-E
           DISPLAY "OPTIONAL OPEN " WS-OSTAT " OUSE=" WS-OUSE-E.
           CLOSE OFILE.
           READ RFILE NEXT AT END DISPLAY "NEXT4 AT END " WS-STAT.
           DISPLAY "NOT REACHED".
           STOP RUN.
