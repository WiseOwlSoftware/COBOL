      *>--- conformance-case
      *> id: SR-12_4_6_4_3-4
      *> rules: [SR-12.4.6.4.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.4.3 SR4 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEMIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "SEQFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       I-O-CONTROL.
           SAME RECORD AREA FOR SEQ-FILE REL-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC              PIC X(5).
       FD  REL-FILE.
       01  REL-REC              PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY               PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           OPEN OUTPUT REL-FILE
           MOVE "HELLO" TO SEQ-REC
           DISPLAY REL-REC
           WRITE SEQ-REC
           MOVE 1 TO WS-KEY
           MOVE "WORLD" TO REL-REC
           DISPLAY SEQ-REC
           WRITE REL-REC
           CLOSE SEQ-FILE
           CLOSE REL-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
           DISPLAY SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT REL-FILE
           MOVE 1 TO WS-KEY
           READ REL-FILE
           DISPLAY REL-REC
           CLOSE REL-FILE
           STOP RUN.
