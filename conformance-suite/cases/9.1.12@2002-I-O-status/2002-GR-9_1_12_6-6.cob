      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-6
      *> rules: [2002-GR-9.1.12.6-6, 2014-GR-9.1.12.6-6]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.6 GR6 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
      *> GR6b: a READ after one that met the end. GR6a: a READ NEXT
      *> after a START that found no record of the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS46.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "IOS46DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT REL-FILE ASSIGN TO "IOS46REL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       FD  REL-FILE.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-KEY  PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SEQ-FILE
               REL-FILE.
       ERR-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "RECORD-ONE" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
           DISPLAY SEQ-REC
           DISPLAY "READ1 " WS-STAT
           READ SEQ-FILE
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY "READ2 " WS-STAT
           READ SEQ-FILE
           DISPLAY "READ3 " WS-STAT
           CLOSE SEQ-FILE
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "AAAA" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 5 TO WS-KEY
           START REL-FILE KEY IS EQUAL TO WS-KEY
               INVALID KEY DISPLAY "NO SUCH RECORD"
           END-START
           DISPLAY "START " WS-STAT
           READ REL-FILE NEXT RECORD
           DISPLAY "READ4 " WS-STAT
           CLOSE REL-FILE
           STOP RUN.
