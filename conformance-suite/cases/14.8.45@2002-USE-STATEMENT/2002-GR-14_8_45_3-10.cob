      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-10
      *> rules: [2002-GR-14.8.45.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.45.3 GR10 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR10: GENERATE executed within range of a BEFORE REPORTING
      *> declarative is unsuccessful and the state of the report is
      *> unchanged, so the declarative is not re-invoked; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFLOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWFLOW.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 80 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-DECL            PIC 9 VALUE 0.
       01  WS-DECL-E          PIC Z9.
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1        PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DET-DECL SECTION.
           USE BEFORE REPORTING DET-LINE.
       DET-PARA.
           ADD 1 TO WS-DECL
           PERFORM AUX-PARA.
       AUX-DECL SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-FILE.
       AUX-PARA.
           GENERATE DET-LINE.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-DECL TO WS-DECL-E
           DISPLAY "DECL" WS-DECL-E
           STOP RUN.
