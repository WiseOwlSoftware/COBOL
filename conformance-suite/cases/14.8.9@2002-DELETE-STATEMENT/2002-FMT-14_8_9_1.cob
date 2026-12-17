      *>--- conformance-case
      *> id: 2002-FMT-14_8_9_1
      *> rules: [2002-FMT-14.8.9.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.9.1 (DELETE statement). A refusal: the rule forbids
      *> line 24 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1639 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "DELTEST.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO REL-KEY
           MOVE "REC-ONE" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN I-O REL-FILE
           DELETE REL-REC RECORD
               INVALID KEY DISPLAY "INVALID"
           END-DELETE
           CLOSE REL-FILE
           STOP RUN.
