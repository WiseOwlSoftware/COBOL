      *>--- conformance-case
      *> id: 1985-GR-VII_4_7_4-16-external
      *> rules: [1985-GR-VII.4.7.4-16]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.4 GR16: a WRITE without the ADVANCING phrase
      *> acts as AFTER ADVANCING 1 LINE, also for an EXTERNAL file
      *> whose ADVANCING WRITE is in ANOTHER program of the run unit
      *> (an external file has one file connector in the run unit, so
      *> its LINAGE-COUNTER is one). The counter of §1985:VII.3.7.4
      *> GR9c shows it: PB5570A writes P1 and P2 plain (counter 2, 3),
      *> PB5570B writes A2 AFTER ADVANCING 2 LINES (5, GR9c.2) and
      *> PB5570A writes P3 plain (6, GR9c.3). A plain WRITE that did
      *> not advance by one gives another value at the second, third
      *> or last line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5570A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "pb5570a.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P-FILE IS EXTERNAL LINAGE IS 20 LINES.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       P-PRINT.
           OPEN OUTPUT P-FILE.
           MOVE "P1" TO P-REC.
           WRITE P-REC.
           PERFORM P-SHOW.
           MOVE "P2" TO P-REC.
           WRITE P-REC.
           PERFORM P-SHOW.
           CALL "PB5570B".
           PERFORM P-SHOW.
           MOVE "P3" TO P-REC.
           WRITE P-REC.
           PERFORM P-SHOW.
           CLOSE P-FILE.
           STOP RUN.
       P-SHOW.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "LC " WS-LC-E.
       END PROGRAM PB5570A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5570B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "pb5570a.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P-FILE IS EXTERNAL LINAGE IS 20 LINES.
       01  P-REC PIC X(4).
       PROCEDURE DIVISION.
       B-PARA.
           MOVE "A2" TO P-REC.
           WRITE P-REC AFTER ADVANCING 2 LINES.
           EXIT PROGRAM.
       END PROGRAM PB5570B.
