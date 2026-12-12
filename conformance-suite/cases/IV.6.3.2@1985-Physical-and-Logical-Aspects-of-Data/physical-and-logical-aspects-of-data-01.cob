      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_6_3_2_1-p3
      *> rules: [1985-GR-IV.6.3.2.1-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.6.3.2.1 p3 (Physical and Logical Aspects of Data
      *> Description). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-06.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.6.3.2.1-p3: Working-Storage describes records and
      * subordinate items developed and processed internally, and items
      * whose values are assigned in the source program (VALUE) and do
      * not change. Expect: REC=ABC12 / K=42 / WS OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSDEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  K      PIC 99 VALUE 42.
       01  REC.
           02 A   PIC X(3).
           02 N   PIC 99.
       01  K-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO A.
           MOVE 12 TO N.
           DISPLAY "REC=" REC.
           MOVE K TO K-E
           DISPLAY "K=" K-E.
           DISPLAY "WS OK".
           EXIT PROGRAM.
       END PROGRAM WSDEMO.
      *>--- test
      *> id: 1985-GR-IV_6_3_2_1-p4
      *> rules: [1985-GR-IV.6.3.2.1-p4]
      *> accept: [85]
      *>---
      *> §1985:IV.6.3.2.1 p4 (Physical and Logical Aspects of Data
      *> Description). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-06.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.6.3.2.1-p4: the Linkage Section of the called program
      * describes items referred to by the caller and the callee; its
      * structure is that of Working-Storage (a 77 entry and a record).
      * Expect: IN B: 07 XY / IN A: 08 XZ
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  CNT    PIC 99 VALUE 7.
       01  GRP.
           02 G1  PIC X VALUE "X".
           02 G2  PIC X VALUE "Y".
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           CALL "LKB" USING CNT GRP.
           MOVE CNT TO CNT-E
           DISPLAY "IN A: " CNT-E " " GRP.
           EXIT PROGRAM.
       END PROGRAM LKA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-CNT-E PIC Z9.
       LINKAGE SECTION.
       77  L-CNT  PIC 99.
       01  L-GRP.
           02 L1  PIC X.
           02 L2  PIC X.
       PROCEDURE DIVISION USING L-CNT L-GRP.
       P0.
           MOVE L-CNT TO L-CNT-E
           DISPLAY "IN B: " L-CNT-E " " L-GRP.
           ADD 1 TO L-CNT.
           MOVE "Z" TO L2.
           EXIT PROGRAM.
       END PROGRAM LKB.
      *>--- test
      *> id: 1985-GR-IV_6_3_2_1-p5
      *> rules: [1985-GR-IV.6.3.2.1-p5]
      *> accept: [85]
      *>---
      *> §1985:IV.6.3.2.1 p5 (Physical and Logical Aspects of Data
      *> Description). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-06.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.6.3.2.1-p5: a Communication Section with an input CD
      * (the interface to the MCS). Expect: COMM OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W   PIC X.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS Q1
           MESSAGE COUNT IS MC.
       01  CIN-REC.
           02 FILLER PIC X(87).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "COMM OK".
           EXIT PROGRAM.
       END PROGRAM COMMS.
      *>--- test
      *> id: 1985-GR-IV_6_3_2_1-p6
      *> rules: [1985-GR-IV.6.3.2.1-p6]
      *> accept: [85]
      *>---
      *> §1985:IV.6.3.2.1 p6 (Physical and Logical Aspects of Data
      *> Description). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-06.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.6.3.2.1-p6: the Report Section describes the content
      * and format of a report; the generated line is read back.
      * Expect: LINE=DETAIL 042 / RPT OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "S06RS.DAT".
           SELECT RIN ASSIGN TO "S06RS.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF
           REPORT IS RPT.
       FD  RIN.
       01  RIN-REC  PIC X(10).
       WORKING-STORAGE SECTION.
       77  N        PIC 999 VALUE 42.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(6) VALUE "DETAIL".
              03 COLUMN 8 PIC 999 SOURCE N.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT RPTF.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPTF.
           OPEN INPUT RIN.
           READ RIN AT END DISPLAY "EOF".
           DISPLAY "LINE=" RIN-REC.
           CLOSE RIN.
           DISPLAY "RPT OK".
           EXIT PROGRAM.
       END PROGRAM RPTSEC.
      *>--- test
      *> id: 1985-SR-IV_6_3_2_1-p2
      *> rules: [1985-SR-IV.6.3.2.1-p2]
      *> accept: [85]
      *>---
      *> §1985:IV.6.3.2.1 p2 (Physical and Logical Aspects of Data
      *> Description). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-06.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.6.3.2.1-p2 CONTROL: one file defined by an FD and
      * two record descriptions written immediately after it, and a
      * report file defined by an FD with a REPORT clause and no record
      * description, its RD in the Report Section.
      * Expect: R1=AB / R2=CDEF / RPT OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S06FS1.DAT".
           SELECT RPTF ASSIGN TO "S06FS2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1  PIC X(2).
       01  R2  PIC X(4).
       FD  RPTF
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W   PIC X.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(6) VALUE "DETAIL".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F1.
           MOVE "AB" TO R1.
           WRITE R1.
           MOVE "CDEF" TO R2.
           WRITE R2.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY "R1=" R1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY "R2=" R2.
           CLOSE F1.
           OPEN OUTPUT RPTF.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPTF.
           DISPLAY "RPT OK".
           EXIT PROGRAM.
       END PROGRAM FSOK.
