      *>--- conformance-case
      *> id: GR-13_18_43_4-12
      *> rules: [GR-13.18.43.4-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE ALL "A" TO VREC
           MOVE 10 TO WS-LEN
           WRITE VREC
           DISPLAY "AFTER WRITE " WS-LEN
           CLOSE VFILE
           OPEN INPUT VFILE
           READ VFILE
           DISPLAY "AFTER READ " WS-LEN
           MOVE 55 TO WS-LEN
           READ VFILE
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY "AFTER EOF " WS-LEN
           CLOSE VFILE
           STOP RUN.
