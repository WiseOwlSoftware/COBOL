      *>--- conformance-case
      *> id: files_9_1_1-p2
      *> rules: [GR-9.1.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.1 (Files): the logical characteristics of a file are
      *> those of its record descriptions, however the physical file
      *> stores them. The DISPLAY lines of its .out are what that
      *> requires of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILERECX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FILERECX3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-NE PIC Z.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBB" TO F1-REC
           WRITE F1-REC
           MOVE "CCC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
              READ F1
                 AT END
                    MOVE "Y" TO WS-EOF
                 NOT AT END
                    ADD 1 TO WS-N
                    MOVE WS-N TO WS-NE
                    DISPLAY WS-NE " " F1-REC
              END-READ
           END-PERFORM
           CLOSE F1
           MOVE WS-N TO WS-NE
           DISPLAY "COUNT " WS-NE
           STOP RUN.
