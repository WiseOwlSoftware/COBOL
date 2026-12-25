      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-4
      *> rules: [SR-13.18.43.3-5, 2002-SR-13.16.41.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.41.2 SR4 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the program DISPLAYs WS-LEN, an unedited
      *> numeric item (PIC 99). It must be MOVEd to a numeric-edited
      *> item and that item DISPLAYed. FROM 5 TO 20 keeps SR4; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.43.3 SR5: 20 is greater than 5. Fails if the range
      *> is refused or 8, a size within it, is not kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VARFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABCDEFGHIJKLMNOPQRST" TO VREC
           MOVE 8 TO WS-LEN
           WRITE VREC
           CLOSE VFILE
           MOVE 0 TO WS-LEN
           OPEN INPUT VFILE
           MOVE SPACES TO VREC
           READ VFILE
               AT END DISPLAY "EOF"
           END-READ
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY VREC(1:8)
           CLOSE VFILE
           STOP RUN.
