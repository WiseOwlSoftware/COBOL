      *>--- conformance-case
      *> id: files_relative_p2
      *> rules: [GR-9.1.7.3-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.7.3 (Relative organization): each area of a relative
      *> file is identified by a relative record number. The DISPLAY
      *> lines of its .out are what that requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORGX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELORGX3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-KEY-E PIC ZZZ9.
       01  WS-FS  PIC XX.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           MOVE 10 TO WS-KEY
           MOVE "TENTH" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE 10 FAILED"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "THIRD" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 10 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "READ 10: INVALID KEY"
               NOT INVALID KEY DISPLAY "READ 10: " RREC
           END-READ
           MOVE 5 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "READ 5: INVALID KEY"
               NOT INVALID KEY DISPLAY "READ 5: " RREC
           END-READ
           MOVE 1 TO WS-KEY
           START RFILE KEY IS NOT LESS THAN WS-KEY
               INVALID KEY DISPLAY "START FAILED"
           END-START
           PERFORM UNTIL WS-EOF = "Y"
               READ RFILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                       DISPLAY "END OF FILE"
                   NOT AT END
                       MOVE WS-KEY TO WS-KEY-E
                       DISPLAY "NEXT " WS-KEY-E " " RREC
               END-READ
           END-PERFORM
           CLOSE RFILE
           STOP RUN.
