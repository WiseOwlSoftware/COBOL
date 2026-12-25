      *>--- conformance-case
      *> id: 2014-GR-12_4_4_10_3-4
      *> rules: [2014-GR-12.4.4.10.3-4, 2014-GR-12.4.4.10.3-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.10.3 GR4; §2014:12.4.4.10.3 GR6 (RECORD DELIMITER
      *> clause). An output test: the program must translate and run at
      *> 2014 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by
      *> inventory-2014 r4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFEAT.
      *> §2014:12.4.4.10.3 GR4: the method that determines the
      *> length of a variable-length record is the one WiseOwl
      *> associates with feature-name-1 (Annex A.1 item 131):
      *> BINARY-SEQUENTIAL a length prefix, LINE-SEQUENTIAL a line
      *> delimiter.  A file written by one and read by the other
      *> does not give the record back; if the name selected
      *> nothing, it would.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BW ASSIGN TO "rdfeat.dat"
               RECORD DELIMITER IS BINARY-SEQUENTIAL.
           SELECT LR ASSIGN TO "rdfeat.dat"
               RECORD DELIMITER IS LINE-SEQUENTIAL.
           SELECT BR ASSIGN TO "rdfeat.dat"
               RECORD DELIMITER IS BINARY-SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  BW RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON WS-W.
       01  BW-REC PIC X(20).
       FD  LR RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON WS-L.
       01  LR-REC PIC X(20).
       FD  BR RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON WS-B.
       01  BR-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-W PIC 99.
       01  WS-L PIC 99.
       01  WS-B PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT BW
           MOVE "AB" TO BW-REC
           MOVE 2 TO WS-W
           WRITE BW-REC
           CLOSE BW
           OPEN INPUT LR
           MOVE SPACES TO LR-REC
           READ LR AT END DISPLAY "L EOF" END-READ
           IF LR-REC (1:2) = "AB"
               DISPLAY "LINE READER SAW THE RECORD"
           ELSE
               DISPLAY "LINE READER SAW THE FRAMING"
           END-IF
           CLOSE LR
           OPEN INPUT BR
           READ BR AT END DISPLAY "B EOF" END-READ
           DISPLAY "B " WS-B " " BR-REC (1:2)
           CLOSE BR
           STOP RUN.
