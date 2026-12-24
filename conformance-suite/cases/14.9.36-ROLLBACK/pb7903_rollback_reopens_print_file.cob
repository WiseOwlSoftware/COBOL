*>--- conformance-case
*> id: pb7903_rollback_reopens_print_file
*> rules: [GR-14.9.36.4-3, GR-14.9.51.4-25]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-37, A.4.3]
*> source-format: free
*>---
*> kb/Work PB7903 - a print file open OUTPUT at the COMMIT, its last line still open (a WRITE AFTER ADVANCING presents the line
*> and does not travel past it, ISO 14.9.51.4 GR25), closed after the COMMIT, which ends that line. ISO 14.9.36.4 GR3 restores
*> the file to its state at the COMMIT: the line end the CLOSE wrote is gone and the file is open again, so the next WRITE AFTER
*> ADVANCING goes one line down from the committed line. P goes through the CLOSE and the ROLLBACK, Q writes the same lines
*> without them, and the two files hold the same lines when they are read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "pb7903p.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS SP.
           SELECT Q ASSIGN TO "pb7903q.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS SQ.
       I-O-CONTROL.
           APPLY COMMIT ON P.
       DATA DIVISION.
       FILE SECTION.
       FD P.
       01 PREC PIC X(4).
       FD Q.
       01 QREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 SP PIC XX.
       01 SQ PIC XX.
       01 AT-END PIC X.
       01 N PIC 99.
       01 N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT Q
           MOVE "L001" TO QREC
           WRITE QREC AFTER ADVANCING 1 LINE
           MOVE "L002" TO QREC
           WRITE QREC AFTER ADVANCING 2 LINES
           CLOSE Q
           OPEN OUTPUT P
           MOVE "L001" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           COMMIT
           CLOSE P
           DISPLAY "CLOSE " SP
           ROLLBACK
           MOVE "L002" TO PREC
           WRITE PREC AFTER ADVANCING 2 LINES
           DISPLAY "WRITE AFTER ROLLBACK " SP
           CLOSE P
           COMMIT
           OPEN INPUT P
           OPEN INPUT Q
           MOVE "N" TO AT-END
           MOVE 0 TO N
           PERFORM UNTIL AT-END = "Y"
               READ Q
                   AT END
                       MOVE "Y" TO AT-END
                       READ P
                           AT END DISPLAY "BOTH END"
                           NOT AT END DISPLAY "P IS LONGER"
                       END-READ
                   NOT AT END
                       ADD 1 TO N
                       READ P
                           AT END DISPLAY "P IS SHORTER"
                       END-READ
                       IF PREC NOT = QREC
                           MOVE N TO N-E
                           DISPLAY "LINE " N-E " DIFFERS: " PREC " " QREC
                       END-IF
               END-READ
           END-PERFORM
           CLOSE P
           CLOSE Q
           STOP RUN.
