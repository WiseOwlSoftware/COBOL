      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-2
      *> rules: [2002-SR-14.8.37.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.2 SR2: "If the organization of the file
      *> referenced by file-name-1 is sequential, either the FIRST or
      *> the LAST phrase shall be specified." The legal side: a START
      *> statement for a sequential file has the FIRST phrase and is
      *> accepted. If it is successful, the next READ gives the first
      *> record; if the physical file does not support it, the
      *> statement gives status 23 and the invalid key condition
      *> (§2002:14.8.37.3 GR20), and the same line is printed. The test
      *> 2002-SR-14_8_37_2-2-2 holds the refusal of a START without
      *> FIRST and LAST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "STSEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       01  WS-FLAG PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SFILE
           MOVE "AAAA" TO SREC
           WRITE SREC
           MOVE "BBBB" TO SREC
           WRITE SREC
           CLOSE SFILE
           OPEN INPUT SFILE
           READ SFILE
           READ SFILE
           START SFILE FIRST
               INVALID KEY MOVE "I" TO WS-FLAG
               NOT INVALID KEY MOVE "N" TO WS-FLAG
           END-START
           IF WS-STAT = "23" AND WS-FLAG = "I"
               DISPLAY "START OK"
           ELSE
               IF WS-STAT = "00" AND WS-FLAG = "N"
                   READ SFILE
                   IF WS-STAT = "00" AND SREC = "AAAA"
                       DISPLAY "START OK"
                   ELSE
                       DISPLAY "READ BAD"
                   END-IF
               ELSE
                   DISPLAY "START BAD"
               END-IF
           END-IF
           CLOSE SFILE
           STOP RUN.
