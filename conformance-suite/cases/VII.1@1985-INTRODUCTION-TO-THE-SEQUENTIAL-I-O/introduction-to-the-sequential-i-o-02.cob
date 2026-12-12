      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_1_2-p1-use-85
      *> rules: [1985-GR-VII.1.2-p1, 1985-GR-VII.1.2-p2]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "The input-output statement is successfully
      *> executed and no further information is available"
      *> Sequential file processing at its level: OUTPUT, EXTEND, I-O
      *> rewrite and INPUT leave three records, the first rewritten,
      *> and no I-O error is raised, so the USE procedure never runs.
      *> Sibling of the withdrawn 1985-GR-VII_1_2-p1
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQLVLU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "G2SEQLVL.DAT"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT TFILE ASSIGN TO "G2SEQLVT.DAT"
               FILE STATUS IS WS-TSTAT.
       I-O-CONTROL.
           SAME RECORD AREA FOR SFILE TFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(4).
       FD  TFILE
           LABEL RECORDS ARE STANDARD.
       01  TREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT  PIC XX.
       01  WS-TSTAT PIC XX.
       01  WS-USE   PIC 9 VALUE 0.
       01  WS-CNT   PIC 9 VALUE 0.
       01  WS-FIRST PIC X(4).
       01  WS-LAST  PIC X(4).
       01  WS-EOF   PIC X VALUE "N".
       01  WS-CNT-E PIC X.
       01  WS-USE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SFILE.
       S-PARA.
           ADD 1 TO WS-USE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "AA" TO SREC. WRITE SREC.
           MOVE "BB" TO SREC. WRITE SREC.
           CLOSE SFILE.
           OPEN EXTEND SFILE.
           MOVE "CC" TO SREC. WRITE SREC.
           CLOSE SFILE.
           OPEN I-O SFILE.
           READ SFILE AT END DISPLAY "BAD EOF1".
           MOVE "AAX" TO SREC.
           REWRITE SREC.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           PERFORM UNTIL WS-EOF = "Y"
               READ SFILE AT END MOVE "Y" TO WS-EOF
               END-READ
               IF WS-EOF = "N"
                   ADD 1 TO WS-CNT
                   IF WS-CNT = 1 MOVE SREC TO WS-FIRST END-IF
                   MOVE SREC TO WS-LAST
               END-IF
           END-PERFORM.
           CLOSE SFILE WITH NO REWIND.
           MOVE WS-CNT TO WS-CNT-E
           MOVE WS-USE TO WS-USE-E
           DISPLAY "COUNT=" WS-CNT-E " FIRST=" WS-FIRST " LAST=" WS-LAST
               " USE=" WS-USE-E.
           IF WS-CNT = 3 AND WS-FIRST = "AAX" AND WS-LAST = "CC"
               AND WS-USE = 0
               DISPLAY "SEQLVL OK"
           ELSE
               DISPLAY "SEQLVL FAIL"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM SEQLVLU.
