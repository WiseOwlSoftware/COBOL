      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_1_3_5-L2_2
      *> rules: [1985-GR-VII.1.3.5-L2.2]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5 GRL2.2 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5END.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "C5F1.DAT"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "C5F2.DAT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "XX".
       01  ST2 PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F2.
           MOVE "AAAA" TO R2.
           WRITE R2.
           MOVE "BBBB" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           PERFORM READ-F2 3 TIMES.
           CLOSE F2.
           OPEN INPUT F1.
           MOVE "XX" TO ST1.
           READ F1
               AT END DISPLAY "F1 AT END"
               NOT AT END DISPLAY "F1 NOT AT END"
           END-READ.
           DISPLAY "F1 READ " ST1.
           CLOSE F1.
           EXIT PROGRAM.
       READ-F2.
           MOVE "XX" TO ST2.
           MOVE SPACES TO R2.
           READ F2
               AT END DISPLAY "F2 AT END"
               NOT AT END DISPLAY "F2 RECORD " R2
           END-READ.
           DISPLAY "F2 READ " ST2.
       END PROGRAM C5END.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-L2_3
      *> rules: [1985-GR-VII.1.3.5-L2.3]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5 GRL2.3 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T38.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "T38DAT"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR-PARA.
           DISPLAY "USE " WS-FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           DISPLAY "OPEN " WS-FS.
           CLOSE F1 WITH LOCK.
           DISPLAY "CLOSE " WS-FS.
           OPEN INPUT F1.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-L2_4
      *> rules: [1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5 GRL2.4 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T42.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO DISK
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           DISPLAY "OPEN " WS-STAT.
           CLOSE F.
           DISPLAY "CLOSE " WS-STAT.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5197_record_contains_range_documents_1985
      *> rules: [1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *>---
      *> kb/Work PB5197 - at COBOL-85 RECORD CONTAINS integer-4 TO integer-5 bounds no WRITE; the _2002 twin states the 2002 edge.
      *>
      *> §1985:VII.1.3.5 (cite.py --check OK) gives the boundary violation '44' for a record "larger than the largest
      *> or smaller than the smallest record allowed by the RECORD IS VARYING clause" only, and §1985:VII.3.8.4 GR14
      *> (OK) says of format 3: "However, in this case, the size of each data record is completely defined in the
      *> record description entry."  The
      *> rule that makes a Format 3 range bound a WRITE is §2002:13.16.41.3 GR19, from COBOL-2002 (see the binds_2002 twin).
      *>
      *> FD FX is 3 TO 5 over records of 2, 4 and 6 bytes: all three WRITEs succeed ('00'), and the Format 2 file GX
      *> (2 TO 6) reads the three records back with sizes 2, 4 and 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5197A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "PB5197A.DAT" FILE STATUS IS ST.
           SELECT GX ASSIGN TO "PB5197A.DAT" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       FD  FX RECORD CONTAINS 3 TO 5 CHARACTERS.
       01  RX2 PIC X(2).
       01  RX4 PIC X(4).
       01  RX6 PIC X(6).
       FD  GX RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON LG.
       01  RG PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "XX".
       01  SG PIC XX VALUE "XX".
       01  LG PIC 99.
       01  LG-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FX.
           MOVE "XX" TO ST. MOVE "22" TO RX2. WRITE RX2.
           DISPLAY "WRITE 2 UNDER 3 TO 5 " ST.
           MOVE "XX" TO ST. MOVE "4444" TO RX4. WRITE RX4.
           DISPLAY "WRITE 4 UNDER 3 TO 5 " ST.
           MOVE "XX" TO ST. MOVE "666666" TO RX6. WRITE RX6.
           DISPLAY "WRITE 6 UNDER 3 TO 5 " ST.
           CLOSE FX.
           OPEN INPUT GX.
           READ GX AT END CONTINUE END-READ.
           MOVE LG TO LG-E
           DISPLAY "G " SG " L=" LG-E " [" RG (1:LG) "]".
           READ GX AT END CONTINUE END-READ.
           MOVE LG TO LG-E
           DISPLAY "G " SG " L=" LG-E " [" RG (1:LG) "]".
           READ GX AT END CONTINUE END-READ.
           MOVE LG TO LG-E
           DISPLAY "G " SG " L=" LG-E " [" RG (1:LG) "]".
           READ GX AT END CONTINUE END-READ.
           DISPLAY "G " SG.
           CLOSE GX.
           EXIT PROGRAM.
       END PROGRAM PB5197A.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-p1
      *> rules: [1985-GR-VII.1.3.5-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.1.3.5 p1 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P08IOS.
      * 1985 VII.1.3.5 p1: the I-O status is set during the I-O
      * statement, before its AT END imperative statement and before
      * an applicable USE procedure, and the FILE STATUS item shows it.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P08F.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSF.
           SELECT G ASSIGN TO "P08NOFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSG.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RECF PIC X(4).
       FD  G.
       01  RECG PIC X(4).
       WORKING-STORAGE SECTION.
       01  FSF PIC XX VALUE "XX".
       01  FSG PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       DECLARATIVES.
       GERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       GERR-1.
           DISPLAY "USE FSG=" FSG.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT F.
           DISPLAY "OPEN-OUT FSF=" FSF.
           MOVE "AAAA" TO RECF.
           WRITE RECF.
           DISPLAY "WRITE FSF=" FSF.
           CLOSE F.
           DISPLAY "CLOSE FSF=" FSF.
           OPEN INPUT F.
           READ F AT END DISPLAY "AT END 1 FSF=" FSF.
           DISPLAY "READ1 FSF=" FSF.
           READ F AT END DISPLAY "AT END 2 FSF=" FSF.
           CLOSE F.
           OPEN INPUT G.
           DISPLAY "AFTER OPEN G FSG=" FSG.
           EXIT PROGRAM.
       END PROGRAM P08IOS.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-p1-use-85
      *> rules: [1985-GR-VII.1.3.5-p1, 1985-GR-VII.1.3.5-p5]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The I-O status is a two-character
      *> conceptual entity"
      *> §1985:VII.1.3.5 p5: "The following is a list of the values
      *> placed in the I-O status": each status shown (00, 10, 35) is
      *> the value that list gives the statement, and only one value
      *> applies to each.
      *> The I-O status is set by each OPEN, READ, WRITE and CLOSE
      *> before any USE procedure runs: 00, 10 and, for the absent
      *> file G, 35 shown inside its USE procedure.
      *> Sibling of the withdrawn 1985-GR-VII_1_3_5-p1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P08IOSU.
      * 1985 VII.1.3.5 p1: the I-O status is set during the I-O
      * statement, before its AT END imperative statement and before
      * an applicable USE procedure, and the FILE STATUS item shows it.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P08F.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSF.
           SELECT G ASSIGN TO "P08NOFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSG.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RECF PIC X(4).
       FD  G.
       01  RECG PIC X(4).
       WORKING-STORAGE SECTION.
       01  FSF PIC XX VALUE "XX".
       01  FSG PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       DECLARATIVES.
       GERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       GERR-1.
           DISPLAY "USE FSG=" FSG.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT F.
           DISPLAY "OPEN-OUT FSF=" FSF.
           MOVE "AAAA" TO RECF.
           WRITE RECF.
           DISPLAY "WRITE FSF=" FSF.
           CLOSE F.
           DISPLAY "CLOSE FSF=" FSF.
           OPEN INPUT F.
           READ F AT END DISPLAY "AT END 1 FSF=" FSF.
           DISPLAY "READ1 FSF=" FSF.
           READ F AT END DISPLAY "AT END 2 FSF=" FSF.
           CLOSE F.
           OPEN INPUT G.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-p3-use-85
      *> rules: [1985-GR-VII.1.3.5-p3]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "any that begin with the digit 3 or 4"
      *> §1985:VII.1.3.5: "because an OPEN statement with the INPUT,
      *> I-O, or EXTEND phrase is attempted on a non-optional file
      *> that is not present"
      *> A status beginning with 3 is critical: the OPEN INPUT of a
      *> non-optional file that is not present ends 35 and the USE
      *> procedure ends the run unit, leaving the implementor nothing
      *> to decide.
      *> Sibling of the withdrawn pb5924-seq-critical-after-use-85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRITUSEU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "NOSUCH85P3U.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT " CLASS " WS-STAT (1:1).
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT SFILE.
           DISPLAY "UNREACHED".
           STOP RUN.
      *>--- test
      *> id: pb5924-seq-critical-after-use-85
      *> rules: [1985-GR-VII.1.3.5-p3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VII.1.3.5 (cite.py: OK): "the implementor determines what action is taken after the execution of any applicable USE AFTER STANDARD EXCEPTION procedure"
      *> After the USE procedure for a critical status (35, 47), control returns
      *> to the statement after the failing one (DOC-A.1-218, GnuCOBOL).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRITUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "NOSUCH85P11.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT SFILE.
           DISPLAY "AFTER OPEN " WS-STAT.
           READ SFILE AT END DISPLAY "AT END" END-READ.
           DISPLAY "AFTER READ " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM CRITUSE.
