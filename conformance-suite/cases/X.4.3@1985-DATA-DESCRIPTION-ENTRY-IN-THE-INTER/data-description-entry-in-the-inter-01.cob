      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_4_3_2
      *> rules: [1985-FMT-X.4.3.2]
      *> accept: [85]
      *>---
      *> §1985:X.4.3.2 (THE DATA DESCRIPTION ENTRY IN THE INTER-PROGRAM
      *> COMMUNICATION MODULE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDIPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-REC IS GLOBAL.
           05  G-A PIC X(3) VALUE "GLB".
           05  G-B PIC X(3) VALUE "REC".
       01  G-CNT IS GLOBAL PICTURE IS 9(3) USAGE IS BINARY
           VALUE IS 7.
       01  E-REC IS EXTERNAL PIC X(5).
       01  L-REC PIC X(5) VALUE "LOCAL".
       01  L-RED REDEFINES L-REC IS GLOBAL PIC X(5).
       01  L-NUM PIC 9(3).
       01  L-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "EXTRN" TO E-REC.
           CALL "DDSUB".
           DISPLAY E-REC.
           MOVE G-CNT TO L-NUM.
           MOVE L-NUM TO L-NUM-E
           DISPLAY L-NUM-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E-REC IS EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY G-A G-B.
           DISPLAY E-REC.
           DISPLAY L-RED.
           ADD 1 TO G-CNT.
           MOVE "BACK" TO E-REC.
           EXIT PROGRAM.
       END PROGRAM DDSUB.
       END PROGRAM DDIPC.
      *>--- test
      *> id: 1985-GR-X_4_3_1-p1
      *> rules: [1985-GR-X.4.3.1-p1]
      *> portable: unverified
      *>---
      *> §1985:X.4.3.1 p1 (THE DATA DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WL.
          05 WL1 PIC X(4) VALUE "LOCA".
       PROCEDURE DIVISION.
       P-1.
           CALL "XIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       DATA DIVISION.
       PROCEDURE DIVISION.
       I-1.
           DISPLAY WL1.
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT.
      *>--- test
      *> id: 1985-GR-X_4_3_4-1
      *> rules: [1985-GR-X.4.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:X.4.3.4 GR1 (THE DATA DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IPCDDE.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-NAME PIC X(5) VALUE "HELLO".
           05  WS-NUM  PIC 9(3) VALUE 42.
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E.
           EXIT PROGRAM.
       END PROGRAM IPCDDE.
