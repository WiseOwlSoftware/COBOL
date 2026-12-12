      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_4_4_2
      *> rules: [1985-FMT-X.4.4.2]
      *> accept: [85]
      *>---
      *> §1985:X.4.4.2 (THE REPORT DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the confirmation pass (the redraft of a
      *> WEAK or WRONG record, whose filed defect was fixed; re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDGLOB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RDGLOB".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       REPORT SECTION.
       RD  RPT-1 IS GLOBAL
           CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15
           FOOTING 18.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           CALL "RDSUB1".
           GENERATE DET-LINE.
           CALL "RDSUB2".
           CLOSE RPT-FILE.
           DISPLAY "RD GLOBAL OK".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSUB1.
       PROCEDURE DIVISION.
       SUB1-PARA.
           INITIATE RPT-1.
           IF PAGE-COUNTER = 1 AND LINE-COUNTER = 0
               DISPLAY "INITIATED"
           ELSE
               DISPLAY "NOT INITIATED".
           EXIT PROGRAM.
       END PROGRAM RDSUB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSUB2.
       PROCEDURE DIVISION.
       SUB2-PARA.
           IF LINE-COUNTER = 3
               DISPLAY "DETAIL ON LINE 3"
           ELSE
               DISPLAY "DETAIL NOT ON LINE 3".
           TERMINATE RPT-1.
           EXIT PROGRAM.
       END PROGRAM RDSUB2.
       END PROGRAM RDGLOB.
      *>--- test
      *> id: 1985-GR-X_4_4_1-p1
      *> rules: [1985-GR-X.4.4.1-p1]
      *> portable: unverified
      *>---
      *> §1985:X.4.4.1 p1 (THE REPORT DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "x16r.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS R.
       REPORT SECTION.
       RD R.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(2) VALUE "DL".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF.
           CALL "XIN".
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       PROCEDURE DIVISION.
       I-1.
           INITIATE R.
           GENERATE DL.
           TERMINATE R.
           DISPLAY "INNER GENERATED".
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT.
      *>--- test
      *> id: 1985-SR-X_4_4_3-1
      *> rules: [1985-SR-X.4.4.3-1]
      *> accept: [85]
      *>---
      *> §1985:X.4.4.3 SR1 (THE REPORT DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "RD OK".
           EXIT PROGRAM.
       END PROGRAM RDIPC.
