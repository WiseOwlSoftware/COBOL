      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_4_2_2
      *> rules: [1985-FMT-X.4.2.2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:X.4.2.2 (THE FILE DESCRIPTION ENTRY IN THE INTER-PROGRAM
      *> COMMUNICATION MODULE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDIPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "FDIPC1".
           SELECT GLB-FILE ASSIGN TO "FDIPC2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS GLB-KEY.
           SELECT RPT-FILE ASSIGN TO "FDIPC3".
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL
           RECORD CONTAINS 5 CHARACTERS.
       01  EXT-REC PIC X(5).
       FD  GLB-FILE IS GLOBAL
           RECORD CONTAINS 5 CHARACTERS.
       01  GLB-REC PIC X(5).
       FD  RPT-FILE IS GLOBAL
           REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  GLB-KEY IS GLOBAL PIC 9(4).
       REPORT SECTION.
       RD  RPT-1.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-FILE.
           CALL "FDSUB".
           CLOSE EXT-FILE.
           OPEN INPUT EXT-FILE.
           READ EXT-FILE AT END DISPLAY "EXT-FILE EMPTY".
           DISPLAY EXT-REC.
           CLOSE EXT-FILE.
           OPEN INPUT GLB-FILE.
           MOVE 1 TO GLB-KEY.
           READ GLB-FILE INVALID KEY DISPLAY "GLB-FILE EMPTY".
           DISPLAY GLB-REC.
           CLOSE GLB-FILE.
           INITIATE RPT-1.
           GENERATE DET-LINE.
           TERMINATE RPT-1.
           CLOSE RPT-FILE.
           DISPLAY "REPORT WRITTEN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "FDIPC1".
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL
           RECORD CONTAINS 5 CHARACTERS.
       01  EXT-REC PIC X(5).
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE "EXTRN" TO EXT-REC.
           WRITE EXT-REC.
           OPEN OUTPUT GLB-FILE.
           MOVE 1 TO GLB-KEY.
           MOVE "GLOBL" TO GLB-REC.
           WRITE GLB-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE GLB-FILE.
           OPEN OUTPUT RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM FDSUB.
       END PROGRAM FDIPC.
      *>--- test
      *> id: 1985-GR-X_4_2_1-p1
      *> rules: [1985-GR-X.4.2.1-p1, 1985-GR-X.4.3.1-p2]
      *> accept: [85]
      *>---
      *> §1985:X.4.2.1 p1; §1985:X.4.3.1 p2 (THE FILE DESCRIPTION ENTRY
      *> IN THE INTER-PROGRAM COMMUNICATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X42A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "x42e.dat".
           SELECT GF ASSIGN TO "x42g.dat".
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 ER1 PIC X(4).
       FD GF IS GLOBAL.
       01 GR.
          05 GR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 WX IS EXTERNAL.
          05 WX1 PIC X(4).
       01 WG IS GLOBAL.
          05 WG1 PIC X(4).
       PROCEDURE DIVISION.
       P-1.
           MOVE "EXT1" TO WX1.
           MOVE "GLB1" TO WG1.
           OPEN OUTPUT EF.
           CALL "X42B".
           CLOSE EF.
           OPEN INPUT EF.
           READ EF AT END DISPLAY "EOF".
           DISPLAY "A READ ER1=" ER1.
           CLOSE EF.
           CALL "X42N".
           OPEN INPUT GF.
           READ GF AT END DISPLAY "EOF".
           DISPLAY "A READ GR1=" GR1.
           CLOSE GF.
           DISPLAY "A WG1=" WG1 " WX1=" WX1.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X42N.
       PROCEDURE DIVISION.
       N-1.
           DISPLAY "N WG1=" WG1.
           MOVE "GLB2" TO WG1.
           OPEN OUTPUT GF.
           MOVE "GREC" TO GR1.
           WRITE GR.
           CLOSE GF.
           EXIT PROGRAM.
       END PROGRAM X42N.
       END PROGRAM X42A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X42B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "x42e.dat".
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 ER1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 WX IS EXTERNAL.
          05 WX1 PIC X(4).
       PROCEDURE DIVISION.
       B-1.
           DISPLAY "B WX1=" WX1.
           MOVE "EXT2" TO WX1.
           MOVE "EREC" TO ER1.
           WRITE ER.
           EXIT PROGRAM.
       END PROGRAM X42B.
      *>--- test
      *> id: 1985-GR-X_4_2_4-2
      *> rules: [1985-GR-X.4.2.4-2]
      *> accept: [85]
      *>---
      *> §1985:X.4.2.4 GR2 (THE FILE DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK-FILE ASSIGN TO WORKFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  WORK-FILE
           LABEL RECORDS ARE STANDARD.
       01  WORK-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WORK-FILE.
           MOVE "HELLO" TO WORK-REC.
           WRITE WORK-REC.
           CLOSE WORK-FILE.
           OPEN INPUT WORK-FILE.
           READ WORK-FILE AT END DISPLAY "EOF".
           DISPLAY WORK-REC.
           CLOSE WORK-FILE.
           EXIT PROGRAM.
       END PROGRAM FDTEST.
      *>--- test
      *> id: g85_f06_07
      *> rules: [1985-GR-X.4.2.4-2]
      *> accept: [85]
      *>---
      *> §1985:X.4.2.4 GR2 - the Inter-Program Communication file
      *>   description entry: G-FILE IS GLOBAL (X-24) and X-FILE IS
      *>   EXTERNAL (X-23), each with LABEL RECORDS, whose rules are
      *>   in the Sequential I-O module.
      *> GLOBAL leg (§1985:X.4.6.4 GR2): the contained program
      *>   G85F0607I writes G-FILE's record without describing the
      *>   file; the container reads it back: "G READ=".
      *> EXTERNAL leg (§1985:X.4.5.4 GR4): the separately compiled
      *>   G85F0607X writes through the same external file connector
      *>   that G85F0607 opened, so the container, after CLOSE and
      *>   OPEN INPUT, reads its own record then the other program's:
      *>   "X READ 1=" and "X READ 2=".
      *> A leg fails if either FD form is refused, if the contained
      *> program cannot reach G-FILE, or if G85F0607X gets a connector
      *> of its own (its WRITE fails or the second record is absent).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0607.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G-FILE ASSIGN TO G85F07G
               ORGANIZATION IS SEQUENTIAL.
           SELECT X-FILE ASSIGN TO G85F07X
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G-FILE IS GLOBAL
           LABEL RECORDS ARE STANDARD.
       01  G-REC PIC X(6).
       FD  X-FILE IS EXTERNAL
           LABEL RECORDS ARE STANDARD.
       01  X-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT G-FILE.
           CALL "G85F0607I".
           CLOSE G-FILE.
           OPEN INPUT G-FILE.
           READ G-FILE AT END MOVE "EOF" TO G-REC.
           DISPLAY "G READ=" G-REC.
           CLOSE G-FILE.
           OPEN OUTPUT X-FILE.
           MOVE "MAIN01" TO X-REC.
           WRITE X-REC.
           CALL "G85F0607X".
           CLOSE X-FILE.
           OPEN INPUT X-FILE.
           READ X-FILE AT END MOVE "EOF" TO X-REC.
           DISPLAY "X READ 1=" X-REC.
           READ X-FILE AT END MOVE "EOF" TO X-REC.
           DISPLAY "X READ 2=" X-REC.
           READ X-FILE AT END MOVE "Y" TO WS-EOF.
           DISPLAY "X AT END=" WS-EOF.
           CLOSE X-FILE.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0607I.
       PROCEDURE DIVISION.
       P-INNER.
           MOVE "INNER1" TO G-REC.
           WRITE G-REC.
           EXIT PROGRAM.
       END PROGRAM G85F0607I.
       END PROGRAM G85F0607.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0607X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X-FILE ASSIGN TO G85F07X
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  X-FILE IS EXTERNAL
           LABEL RECORDS ARE STANDARD.
       01  X-REC PIC X(6).
       PROCEDURE DIVISION.
       P-X.
           MOVE "SEPX02" TO X-REC.
           WRITE X-REC.
           EXIT PROGRAM.
       END PROGRAM G85F0607X.
      *>--- test
      *> id: 1985-SR-X_4_2_3-3
      *> rules: [1985-SR-X.4.2.3-3]
      *> accept: [85]
      *>---
      *> §1985:X.4.2.3 SR3 (THE FILE DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "REPORT DONE".
           EXIT PROGRAM.
       END PROGRAM RWTEST.
