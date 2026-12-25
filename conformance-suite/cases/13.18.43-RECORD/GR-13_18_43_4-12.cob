      *>--- conformance-case
      *> id: GR-13_18_43_4-12
      *> rules: [GR-13.18.43.4-12, 2014-GR-13.18.43.3-12,
      *>    2002-GR-13.16.41.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR12 (RECORD clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECDEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "RECDEP.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-LEN  PIC 9(3).
       01  WS-STAT PIC XX.
       01  WS-LEN-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE ALL "A" TO VREC
           MOVE 10 TO WS-LEN
           WRITE VREC
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "AFTER WRITE " WS-LEN-E
           CLOSE VFILE
           OPEN INPUT VFILE
           READ VFILE
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "AFTER READ " WS-LEN-E
           MOVE 55 TO WS-LEN
           READ VFILE
               AT END DISPLAY "AT END"
           END-READ
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "AFTER EOF " WS-LEN-E
           CLOSE VFILE
           STOP RUN.
