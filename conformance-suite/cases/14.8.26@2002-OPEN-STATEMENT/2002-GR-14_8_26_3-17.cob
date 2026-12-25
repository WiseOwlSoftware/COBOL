      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-17
      *> rules: [2002-GR-14.8.26.3-17, 2014-GR-14.9.26.3-17]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-34]
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.3 GR17 (§2002:14.8.26.3 GR17), the current volume
      *> pointer after an OPEN statement: a) at the first or only reel
      *> or unit if INPUT or I-O is specified, b) at the one that
      *> contains the last record if EXTEND is specified, c) at the
      *> newly created one for an unavailable file.
      *> The records tell where the pointer stands: OUTPUT creates the
      *> file and its two records are read back, EXTEND adds CCCC after
      *> the last record, and INPUT and I-O each read AAAA first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENVOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "OPENVOL.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAAA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BBBB" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN EXTEND SEQ-FILE
           MOVE "CCCC" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY SEQ-REC
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           OPEN I-O SEQ-FILE
           READ SEQ-FILE
               AT END
                   DISPLAY "NO RECORD"
               NOT AT END
                   DISPLAY "FIRST " SEQ-REC
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
