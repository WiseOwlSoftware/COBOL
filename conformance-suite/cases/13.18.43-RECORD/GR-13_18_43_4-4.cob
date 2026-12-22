      *>--- conformance-case
      *> id: GR-13_18_43_4-4
      *> rules: [GR-13.18.43.4-4, 2014-GR-13.18.43.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.43.4 GR4 (RECORD clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.43.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BITF ASSIGN TO "BITF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  BITF
           RECORD IS VARYING IN SIZE DEPENDING ON WS-LEN.
       01  BREC PIC 1(3) USAGE BIT.
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9.
       01  WS-FS  PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT BITF
           MOVE B"101" TO BREC
           MOVE 2 TO WS-LEN
           WRITE BREC
           DISPLAY "WRITE2 " WS-FS
           MOVE 1 TO WS-LEN
           WRITE BREC
           DISPLAY "WRITE1 " WS-FS
           CLOSE BITF
           MOVE 0 TO WS-LEN
           MOVE B"000" TO BREC
           OPEN INPUT BITF
           READ BITF
           DISPLAY "READ " WS-FS " " WS-LEN
           IF BREC = B"101"
               DISPLAY "BITS OK"
           ELSE
               DISPLAY "BITS BAD"
           END-IF
           CLOSE BITF
           STOP RUN.
