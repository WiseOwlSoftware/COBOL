      *>--- conformance-case
      *> id: files_relative_p1
      *> rules: [GR-9.1.7.3-p1, GR-9.1.7.3-p2, GR-9.1.7.3-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.7.3 (Relative organization): a relative file is a
      *> serial string of areas each able to hold one logical record.
      *> The DISPLAY lines of its .out are what that requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORGX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELFILE ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RELFILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-KEY-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELFILE
           MOVE 3 TO WS-KEY
           MOVE "BBBBB" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE ERR 3"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "AAAAA" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE ERR 1"
           END-WRITE
           MOVE 5 TO WS-KEY
           MOVE "CCCCC" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE ERR 5"
           END-WRITE
           CLOSE RELFILE
           OPEN INPUT RELFILE
           MOVE 5 TO WS-KEY
           PERFORM READ-ONE
           MOVE 1 TO WS-KEY
           PERFORM READ-ONE
           MOVE 2 TO WS-KEY
           PERFORM READ-ONE
           MOVE 3 TO WS-KEY
           PERFORM READ-ONE
           CLOSE RELFILE
           STOP RUN.
       READ-ONE.
           MOVE WS-KEY TO WS-KEY-E
           READ RELFILE
               INVALID KEY DISPLAY "KEY " WS-KEY-E " NONE"
               NOT INVALID KEY DISPLAY "KEY " WS-KEY-E " " REL-REC
           END-READ.
