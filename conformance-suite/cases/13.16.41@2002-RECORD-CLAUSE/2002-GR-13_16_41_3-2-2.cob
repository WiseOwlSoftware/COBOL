      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-2-2
      *> rules: [2002-GR-13.16.41.3-2, 2014-GR-13.18.43.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR2: the RECORD clause gives the size of
      *> the record area. The record description holds 4 bytes and
      *> RECORD CONTAINS 8, so two WRITEs give two 8-byte records,
      *> read back through a second file description. A compiler that
      *> sized the area from the description would give one record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECAREA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "recarea.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FR ASSIGN TO "recarea.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FW
           RECORD CONTAINS 8 CHARACTERS.
       01  W-REC PIC X(4).
       FD  FR
           RECORD CONTAINS 8 CHARACTERS.
       01  R-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-N   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FW
           MOVE "AAAA" TO W-REC
           WRITE W-REC
           MOVE "BBBB" TO W-REC
           WRITE W-REC
           CLOSE FW
           OPEN INPUT FR
           PERFORM UNTIL WS-EOF = "Y"
               READ FR
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-N
                       DISPLAY "REC=" R-REC (1:4)
               END-READ
           END-PERFORM
           CLOSE FR
           DISPLAY "COUNT=" WS-N
           STOP RUN.
