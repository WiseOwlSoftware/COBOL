      *>--- conformance-case
      *> id: w85_pb7142_rd_absent_lengths_read_back
      *> rules: [1985-GR-VII.2.8.4-4, 1985-GR-VII.2.8.4-1,
      *>    2014-GR-12.4.4.10.3-5]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.8.4 GR4: with no RECORD DELIMITER clause "the
      *> method used for determining the length of a variable length
      *> record is specified by the implementor". Whatever the method,
      *> GR1: "Any method used will not be reflected in the record area
      *> or the record size used within the program", and READ sets the
      *> DEPENDING ON item to "the number of character positions in the
      *> record just read" (§1985:VII.3.8.4 GR11). So records of 3, 8
      *> and 5 characters read back as written, under every method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDGR4.
      * No RECORD DELIMITER clause: VII.2.8.4 GR4 leaves the method to
      * the implementor, and GR1 keeps any method out of the record
      * area and record size, so lengths written are lengths read.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F4 ASSIGN TO "rdgr4.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F4
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON WS-LEN.
       01 F4-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST    PIC XX.
       01 WS-LEN   PIC 9(2).
       01 WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F4
           MOVE 3 TO WS-LEN
           MOVE "PQR" TO F4-REC
           WRITE F4-REC
           MOVE 8 TO WS-LEN
           MOVE "PQRSTUVW" TO F4-REC
           WRITE F4-REC
           MOVE 5 TO WS-LEN
           MOVE "ABCDE" TO F4-REC
           WRITE F4-REC
           CLOSE F4
           OPEN INPUT F4
           PERFORM READ-ONE 3 TIMES
           READ F4 AT END DISPLAY "EOF ST=" WS-ST END-READ
           CLOSE F4
           STOP RUN.
       READ-ONE.
           MOVE 99 TO WS-LEN
           READ F4 AT END DISPLAY "UNEXPECTED EOF" END-READ
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "ST=" WS-ST " LEN=" WS-LEN-E " [" F4-REC(1:WS-LEN)
               "]".
