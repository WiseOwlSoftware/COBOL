      *>--- conformance-case
      *> id: w85_pb7178_pin_sequential_boundary
      *> rules: [1985-GR-VII.4.7.4-14]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE. The row is implementor-only (the refuter upheld
      *> it): "When an attempt is made to write beyond the externally
      *> defined boundaries of a sequential file" (§1985:VII.4.7.4
      *> GR14) leaves where those boundaries lie to the implementor
      *> (§1985:VII.1.3.5 GRL2.3b: "The implementor specifies the
      *> manner in which these boundaries are defined"), so no portable
      *> program can reach one.
      *> This test pins WiseOwl's own choice (docs/conformance
      *> DOC-A.1-108): the boundary of a sequential file is the
      *> capacity of the host medium and there is no record-count or
      *> size limit below it. A program that writes 5000 records of 20
      *> characters (100000 characters, far below any medium's
      *> capacity) meets no boundary: every WRITE leaves I-O status 00,
      *> so the exception condition of GR14 never exists, and reading
      *> the file back returns all 5000 records in order, the last one
      *> record 5000.
      *> Expected: BAD 0000 (no WRITE answered other than 00), READ 5000
      *> records, LAST 05000 REC, and every OPEN and CLOSE 00. Each leg
      *> can fail: an invented record limit answers 34 at some WRITE
      *> and raises BAD; a lost record lowers READ; a record kept
      *> out of order changes LAST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PSBD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "w85pb7178.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SEQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC.
           05  SEQ-NO   PIC 9(5).
           05  SEQ-TAG  PIC X(15).
       WORKING-STORAGE SECTION.
       01  SEQ-STATUS   PIC XX.
       01  WS-N         PIC 9(5).
       01  BAD-COUNT    PIC 9(4) VALUE 0.
       01  READ-COUNT   PIC 9(5) VALUE 0.
       01  LAST-REC     PIC X(20).
       01  EOF-FLAG     PIC X VALUE "N".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT SEQ-FILE.
           DISPLAY "OPEN  " SEQ-STATUS.
           PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 5000
               MOVE WS-N TO SEQ-NO
               MOVE " REC" TO SEQ-TAG
               WRITE SEQ-REC
               IF SEQ-STATUS NOT = "00"
                   ADD 1 TO BAD-COUNT
               END-IF
           END-PERFORM.
           DISPLAY "BAD   " BAD-COUNT.
           CLOSE SEQ-FILE.
           DISPLAY "CLOSE " SEQ-STATUS.
           OPEN INPUT SEQ-FILE.
           DISPLAY "OPEN  " SEQ-STATUS.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ SEQ-FILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       ADD 1 TO READ-COUNT
                       MOVE SEQ-REC TO LAST-REC
               END-READ
           END-PERFORM.
           DISPLAY "READ  " READ-COUNT.
           DISPLAY "LAST  " LAST-REC.
           CLOSE SEQ-FILE.
           DISPLAY "CLOSE " SEQ-STATUS.
           STOP RUN.
