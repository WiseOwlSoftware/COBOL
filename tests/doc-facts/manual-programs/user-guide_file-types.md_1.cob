       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK ASSIGN TO "work".
           SELECT OUTF ASSIGN TO "out.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD WORK.
       01 W-REC.
          05 W-KEY PIC X(3).
          05 W-NO  PIC 9.
       FD OUTF.
       01 O-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 AT-END-FLAG PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           SORT WORK ON ASCENDING KEY W-KEY
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS FILL-SORT
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL AT-END-FLAG = 1
               READ OUTF
                   AT END MOVE 1 TO AT-END-FLAG
                   NOT AT END DISPLAY O-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
       FILL-SORT.
           MOVE "bbb1" TO W-REC
           RELEASE W-REC
           MOVE "aaa2" TO W-REC
           RELEASE W-REC
           MOVE "bbb3" TO W-REC
           RELEASE W-REC.
