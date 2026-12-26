       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LEDGER ASSIGN TO "ledger.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS S1.
       I-O-CONTROL.
           APPLY COMMIT ON LEDGER.
       DATA DIVISION.
       FILE SECTION.
       FD LEDGER.
       01 L-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 AT-END-FLAG PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LEDGER
           MOVE "opening" TO L-REC
           WRITE L-REC
           COMMIT
           MOVE "mistake" TO L-REC
           WRITE L-REC
           ROLLBACK
           MOVE "correct" TO L-REC
           WRITE L-REC
           COMMIT
           CLOSE LEDGER
           OPEN INPUT LEDGER
           PERFORM UNTIL AT-END-FLAG = 1
               READ LEDGER
                   AT END MOVE 1 TO AT-END-FLAG
                   NOT AT END DISPLAY L-REC
               END-READ
           END-PERFORM
           CLOSE LEDGER
           STOP RUN.
