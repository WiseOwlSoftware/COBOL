      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_3_2_2
      *> rules: [1985-FMT-VII.3.2.2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.2.2 (THE FILE DESCRIPTION ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FDTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 10 CHARACTERS
           LABEL RECORDS ARE STANDARD
           DATA RECORD IS R1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ALPHA-ONE1" TO R1.
           WRITE R1.
           MOVE "BETA-TWO-2" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY R1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY R1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM FDTEST.
      *>--- test
      *> id: 1985-GR-VII_3_2_1-p1
      *> rules: [1985-GR-VII.3.2.1-p1, 1985-SR-VII.3.1.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VII.3.2.1 p1; §1985:VII.3.1.1 p1 (THE FILE DESCRIPTION
      *> ENTRY). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-13.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-13 probe: 1985-SR-VII.3.1.1-p1. An FD entry with every
      * independent clause of the sequential file description, ended
      * by a period. Refusal twin: fdnoper.cob (the period removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "S13FDALL.DAT"
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 6 CHARACTERS
           LABEL RECORDS ARE STANDARD
           VALUE OF FILE-ID IS "S13FDALL.DAT"
           DATA RECORDS ARE SREC SREC2
           LINAGE IS 10 LINES WITH FOOTING AT 8
               LINES AT TOP 1 LINES AT BOTTOM 1
           CODE-SET IS ASC.
       01  SREC  PIC X(6).
       01  SREC2 PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  LINAGE-COUNTER-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "ROW001" TO SREC.
           WRITE SREC.
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "LINAGE-COUNTER " LINAGE-COUNTER-E.
           CLOSE SFILE.
           DISPLAY "CLOSE " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM FDALL.
      *>--- test
      *> id: g85_f17_02
      *> rules: [1985-GR-VII.3.2.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.3.2.4 GR1 - a file description entry associates
      *> file-name-1 with a file connector. Two sequential FDs each get
      *> their own connector: records written through SQ-A are read back
      *> through SQ-A, those of SQ-B through SQ-B, and OPEN of one does
      *> not touch the other's status. A shared or crossed connector
      *> shows the other file's record or a wrong count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1702.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-A ASSIGN TO "G85F17SA.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT SQ-B ASSIGN TO "G85F17SB.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-A.
       01  SQ-A-REC PIC X(6).
       FD  SQ-B.
       01  SQ-B-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       01  ST-B PIC XX.
       01  CNT PIC 9 VALUE 0.
       01  EOF PIC X VALUE "N".
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "XX" TO ST-B.
           OPEN OUTPUT SQ-A.
           DISPLAY "OPEN A " ST-A " B " ST-B.
           OPEN OUTPUT SQ-B.
           MOVE "AREC01" TO SQ-A-REC.
           WRITE SQ-A-REC.
           MOVE "AREC02" TO SQ-A-REC.
           WRITE SQ-A-REC.
           MOVE "BREC01" TO SQ-B-REC.
           WRITE SQ-B-REC.
           CLOSE SQ-A SQ-B.
           OPEN INPUT SQ-A SQ-B.
           PERFORM READ-A UNTIL EOF = "Y".
           MOVE CNT TO CNT-E
           DISPLAY "A COUNT " CNT-E.
           MOVE 0 TO CNT.
           MOVE "N" TO EOF.
           PERFORM READ-B UNTIL EOF = "Y".
           MOVE CNT TO CNT-E
           DISPLAY "B COUNT " CNT-E.
           CLOSE SQ-A SQ-B.
           EXIT PROGRAM.
       READ-A.
           READ SQ-A AT END MOVE "Y" TO EOF.
           IF EOF = "N"
               ADD 1 TO CNT
               DISPLAY "A " SQ-A-REC.
       READ-B.
           READ SQ-B AT END MOVE "Y" TO EOF.
           IF EOF = "N"
               ADD 1 TO CNT
               DISPLAY "B " SQ-B-REC.
       END PROGRAM G85F1702.
