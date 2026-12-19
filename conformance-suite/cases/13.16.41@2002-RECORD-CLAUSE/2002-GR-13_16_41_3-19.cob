      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-19
      *> rules: [2002-GR-13.16.41.3-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR19 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR19 governs format 3 (RECORD CONTAINS integer-4
      *> TO integer-5); the test uses format 2 VARYING DEPENDING ON
      *> (GR14) and DISPLAYs unedited numeric WS-CNT; what the text
      *> leaves to the implementor, which this test does not show: GR17:
      *> 'It is implementor defined whether format 3 of the RECORD
      *> clause produces fixed-length records or variable-length
      *> records.' This leaves open how many bytes a format 3 WRITE
      *> writes, so only an in-range write is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VARFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD CONTAINS 5 TO 10 CHARACTERS.
       01  VREC-S PIC X(5).
       01  VREC-L PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT  PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABCDE" TO VREC-S
           WRITE VREC-S
           DISPLAY "WRITE 5 " WS-STAT
           MOVE "FGHIJKLMNO" TO VREC-L
           WRITE VREC-L
           DISPLAY "WRITE 10 " WS-STAT
           CLOSE VFILE
           OPEN INPUT VFILE
           READ VFILE
               AT END DISPLAY "EARLY END"
               NOT AT END DISPLAY "REC " VREC-L (1:5)
           END-READ
           READ VFILE
               AT END DISPLAY "EARLY END"
               NOT AT END DISPLAY "REC " VREC-L
           END-READ
           READ VFILE
               AT END DISPLAY "END"
               NOT AT END DISPLAY "EXTRA"
           END-READ
           CLOSE VFILE
           STOP RUN.
