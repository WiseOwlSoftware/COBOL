      *>--- conformance-case
      *> id: 2014-FMT-12_4_4_10_1
      *> rules: [2014-FMT-12.4.4.10.1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.10.1, the RECORD DELIMITER clause, whose phrases
      *> need a tape or a name of the implementor. The program leaves
      *> the clause out, as the file control entry lets it, and records
      *> of 3 and 10 characters come back with their own lengths; a
      *> compiler that needs the clause for records of variable length,
      *> or that loses a length, prints another line. BYTE-LENGTH: a
      *> RECORD clause and its DEPENDING ON item count bytes, so the
      *> lengths are taken in bytes and turned into characters for the
      *> DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECDELIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELIMF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 CHARACTERS
               DEPENDING ON WS-LEN.
       01  F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-CH  PIC 99.
       01  WS-LEN-E PIC Z9.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ABC" TO F-REC
           MOVE FUNCTION BYTE-LENGTH (F-REC (1:3)) TO WS-LEN
           WRITE F-REC
           MOVE "HELLOWORLD" TO F-REC
           MOVE FUNCTION BYTE-LENGTH (F-REC (1:10)) TO WS-LEN
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       COMPUTE WS-CH =
                           WS-LEN / FUNCTION BYTE-LENGTH (F-REC (1:1))
                       MOVE WS-CH TO WS-LEN-E
                       DISPLAY WS-LEN-E " " F-REC(1:WS-CH)
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
