      *>--- conformance-case
      *> id: read_into_sends_a_zero_length_record
      *> rules: [GR-13.18.43.4-16, 2014-GR-13.18.43.3-16,
      *>    2002-GR-13.16.41.3-16]
      *> accept: {from: 2002}
      *> requires: [A.3-43]
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR16 (§2014:13.18.43.3 and §2002:13.16.41.3
      *> GR16 the same): with the INTO phrase the number of bytes sent
      *> is the content of the DEPENDING ON item. "If the number of
      *> bytes determined as above is zero, the record is a zero-length
      *> item", and the MOVE of one to an alphanumeric item gives
      *> spaces (§2023:14.9.25.4 GR2). The record area holds # before
      *> the READ, so a compiler that takes the length zero for no
      *> length and sends the whole area shows them; one that moves
      *> nothing shows hyphens.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16RZL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "A16RZLS.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-ST.
           SELECT RL ASSIGN TO "A16RZLR.DAT"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ RECORD IS VARYING IN SIZE FROM 0 TO 20 CHARACTERS
               DEPENDING ON W-L.
       01  SQ-REC PIC X(20).
       FD  RL RECORD IS VARYING IN SIZE FROM 0 TO 20 CHARACTERS
               DEPENDING ON W-L.
       01  RL-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  W-ST PIC XX.
       01  W-L PIC 99.
       01  W-E PIC Z9.
       01  W-Z PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO W-L
           OPEN OUTPUT SQ
           MOVE SPACES TO SQ-REC
           WRITE SQ-REC
           CLOSE SQ
           MOVE 99 TO W-L
           OPEN INPUT SQ
           MOVE ALL "#" TO SQ-REC
           MOVE ALL "-" TO W-Z
           READ SQ INTO W-Z
               AT END DISPLAY "WRONG: AT END"
           END-READ
           MOVE W-L TO W-E
           DISPLAY "SQ " W-ST " " W-E " [" W-Z "]"
           CLOSE SQ
           MOVE 0 TO W-L
           OPEN OUTPUT RL
           MOVE SPACES TO RL-REC
           WRITE RL-REC
           CLOSE RL
           MOVE 99 TO W-L
           OPEN INPUT RL
           MOVE ALL "#" TO RL-REC
           MOVE ALL "-" TO W-Z
           READ RL INTO W-Z
               AT END DISPLAY "WRONG: AT END"
           END-READ
           MOVE W-L TO W-E
           DISPLAY "RL " W-ST " " W-E " [" W-Z "]"
           CLOSE RL
           STOP RUN.
