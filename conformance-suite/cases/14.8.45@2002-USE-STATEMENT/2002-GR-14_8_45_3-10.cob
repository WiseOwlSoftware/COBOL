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
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFLOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWFLOW.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWFLOW.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 80 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 80 CHARACTERS.
       01  IN-REC.
           05 IN-TAG          PIC X(3).
           05 FILLER          PIC X(77).
       WORKING-STORAGE SECTION.
       01  WS-DECL            PIC 9 VALUE 0.
       01  WS-COUNT           PIC 9 VALUE 0.
       01  WS-EOF             PIC X VALUE "N".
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
           USE AFTER STANDARD ERROR PROCEDURE ON IN-FILE.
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
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-TAG = "DET"
                           ADD 1 TO WS-COUNT
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           DISPLAY "DECL " WS-DECL
           DISPLAY "LINES " WS-COUNT
           STOP RUN.
