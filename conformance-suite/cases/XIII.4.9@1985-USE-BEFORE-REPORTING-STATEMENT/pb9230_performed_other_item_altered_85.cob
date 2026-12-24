      *>--- conformance-case
      *> id: pb9230_performed_other_item_altered_85
      *> rules: [1985-SR-XIII.4.9.3-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:XIII.4.9.3 SR4: "A USE BEFORE REPORTING procedure must
      *> not alter the value of any control data item." The procedure
      *> PERFORMs a paragraph of another declarative section, which
      *> stores into WS-SEQ, no control data item: legal. It runs before
      *> each of the two detail lines, so WS-SEQ ends 2; ERR-C, which
      *> stores into WS-GRP, is in no range the procedure PERFORMs, so
      *> WS-GRP keeps 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9230C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb9230c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-GRP PIC 9 VALUE 1.
       01 WS-SEQ PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-1 CONTROL IS WS-GRP
           PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-SEQ.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           PERFORM ERR-P.
       ERR-SEC SECTION.
           USE AFTER ERROR PROCEDURE ON OUTPUT.
       ERR-P.
           ADD 1 TO WS-SEQ.
       ERR-C.
           MOVE 2 TO WS-GRP.
       END DECLARATIVES.
       MAIN-S SECTION.
       M1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY WS-GRP WS-SEQ.
           STOP RUN.
