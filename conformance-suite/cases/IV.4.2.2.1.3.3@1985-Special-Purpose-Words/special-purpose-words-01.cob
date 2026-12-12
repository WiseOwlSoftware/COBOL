      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_3_3_1-1
      *> rules: [1985-GR-IV.4.2.2.1.3.3.1-1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.3.3.1 GR1 (Special Purpose Words). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.2.2.1.3.3.1-1: DEBUG-ITEM special register.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P10DEBUG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. MY-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P-TWO.
       DBG-1.
           DISPLAY "DBG-NAME=" DEBUG-NAME.
       END DECLARATIVES.
       MAIN SECTION.
       P-ONE.
           PERFORM P-TWO.
           EXIT PROGRAM.
       P-TWO.
           DISPLAY "IN-P-TWO".
       END PROGRAM P10DEBUG.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_3_3_1-2
      *> rules: [1985-GR-IV.4.2.2.1.3.3.1-2, 1985-SR-IV.4.2.2.1.3.3.1-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.3.3.1 GR2; §1985:IV.4.2.2.1.3.3.1 p1 (Special
      *> Purpose Words). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-03.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.1.3.3.1-p1 / -2: LINAGE-COUNTER is a
      * special register usable as an identifier of its category,
      * qualified by its file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09LINAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO P09RPT.
           SELECT RPT2 ASSIGN TO P09RPT2.
       DATA DIVISION.
       FILE SECTION.
       FD RPT LINAGE IS 10 LINES.
       01 RPT-REC PIC X(20).
       FD RPT2 LINAGE IS 5 LINES.
       01 RPT2-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       01 M PIC 99.
       01  N-E PIC Z9.
       01  M-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT RPT2.
           MOVE "LINE" TO RPT-REC.
           WRITE RPT-REC.
           WRITE RPT-REC.
           WRITE RPT-REC.
           WRITE RPT2-REC FROM RPT-REC.
           MOVE LINAGE-COUNTER OF RPT TO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           ADD LINAGE-COUNTER IN RPT2 LINAGE-COUNTER OF RPT GIVING M.
           MOVE M TO M-E
           DISPLAY "M=" M-E.
           IF LINAGE-COUNTER OF RPT2 = 1 DISPLAY "Q=T"
               ELSE DISPLAY "Q=F".
           CLOSE RPT RPT2.
           EXIT PROGRAM.
       END PROGRAM P09LINAGE.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_3_3_1-3
      *> rules: [1985-GR-IV.4.2.2.1.3.3.1-3, 1985-GR-IV.4.2.2.1.3.3.1-4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.3.3.1 GR3; §1985:IV.4.2.2.1.3.3.1 GR4 (Special
      *> Purpose Words). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-03.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.2.2.1.3.3.1-3 / -4: LINE-COUNTER and
      * PAGE-COUNTER special registers of the Report Writer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11RW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO P11REP.
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 LC PIC 99.
       01 PC PIC 99.
       01  LC-E PIC Z9.
       01  PC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3.
       01 DL TYPE IS DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(4) VALUE "DET ".
          05 COLUMN 6 PIC 99 SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRTF.
           INITIATE R1.
           GENERATE DL.
           GENERATE DL.
           MOVE LINE-COUNTER OF R1 TO LC.
           MOVE PAGE-COUNTER TO PC.
           MOVE LC TO LC-E
           MOVE PC TO PC-E
           DISPLAY "LC=" LC-E " PC=" PC-E.
           TERMINATE R1.
           CLOSE PRTF.
           EXIT PROGRAM.
       END PROGRAM P11RW.
