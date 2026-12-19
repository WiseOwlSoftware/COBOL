      *>--- conformance-case
      *> id: SR-13_18_16_3-2
      *> rules: [SR-13.18.16.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.16.3 SR2 (CONTROL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLWS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X.
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC X.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  DTL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X SOURCE WS-KEY.
       01  CFG TYPE CONTROL FOOTING WS-KEY LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SEC SECTION.
           USE BEFORE REPORTING CFG.
       CF-PARA.
           ADD 1 TO WS-CNT
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "CF " WS-CNT-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           DISPLAY "GEN " WS-KEY
           GENERATE DTL
           DISPLAY "GEN " WS-KEY
           GENERATE DTL
           MOVE "B" TO WS-KEY
           DISPLAY "GEN " WS-KEY
           GENERATE DTL
           MOVE "C" TO WS-KEY
           DISPLAY "GEN " WS-KEY
           GENERATE DTL
           DISPLAY "GEN " WS-KEY
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
