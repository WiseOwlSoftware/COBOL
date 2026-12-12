      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_5_5_2
      *> rules: [1985-FMT-X.5.5.2]
      *> accept: [85]
      *>---
      *> §1985:X.5.5.2 (THE USE STATEMENT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS GLOBAL.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1.
       F1-ERR-PARA.
           DISPLAY "DECL " WS-STAT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           CALL "INNERP".
           CLOSE F1.
           DISPLAY "DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       P1.
           READ F1.
           DISPLAY "BACK " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
      *>--- test
      *> id: g85_bf10_13
      *> rules: [1985-GR-X.5.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:X.5.5.4 GR1 - "only the first qualifying declarative will be
      *> selected for execution", in the order a. the program containing the
      *> statement, b. a GLOBAL declarative in the directly containing program,
      *> c. rule b applied outward to the outermost program.
      *> G85BF1013 (outer) owns the GLOBAL files GF and GG and has GLOBAL
      *> declaratives for both; G85BF1013M (in it) has a NON-global declarative
      *> for GF and a GLOBAL one for GG; G85BF1013N (in M) has none. Each READ
      *> past the one record is the at end condition, I-O status 10.
      *>   MID-L-GF 10   : M's own statement - rule a, M's own declarative.
      *>   OUTER-G-GF 10 : N's statement on GF - N has none, M's is not GLOBAL
      *>                   (rule b fails at M), rule c reaches the outer GLOBAL.
      *>   MID-G-GG 10   : N's statement on GG - rule b selects M's GLOBAL one,
      *>                   and only it (the outer GLOBAL GG declarative is not).
      *>   OUTER-G-GG 10 : the outer program's own statement - rule a.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1013.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "bf1013f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GF-ST.
           SELECT GG ASSIGN TO "bf1013g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GG-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  GF GLOBAL
           LABEL RECORDS ARE STANDARD.
       01  GF-REC                  PIC X(4).
       FD  GG GLOBAL
           LABEL RECORDS ARE STANDARD.
       01  GG-REC                  PIC X(4).
       WORKING-STORAGE SECTION.
       01  GF-ST                   PIC XX GLOBAL.
       01  GG-ST                   PIC XX GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       O-GF SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
       O-GF-P.
           DISPLAY "OUTER-G-GF " GF-ST.
       O-GG SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GG.
       O-GG-P.
           DISPLAY "OUTER-G-GG " GG-ST.
       END DECLARATIVES.
       O-MAIN SECTION.
       O-1.
           OPEN OUTPUT GF.
           MOVE "F001" TO GF-REC.
           WRITE GF-REC.
           CLOSE GF.
           OPEN OUTPUT GG.
           MOVE "G001" TO GG-REC.
           WRITE GG-REC.
           CLOSE GG.
           CALL "G85BF1013M".
           OPEN INPUT GG.
           READ GG.
           READ GG.
           CLOSE GG.
           DISPLAY "OUTER END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1013M.
       PROCEDURE DIVISION.
       DECLARATIVES.
       M-GF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON GF.
       M-GF-P.
           DISPLAY "MID-L-GF " GF-ST.
       M-GG SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GG.
       M-GG-P.
           DISPLAY "MID-G-GG " GG-ST.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-1.
           OPEN INPUT GF.
           READ GF.
           READ GF.
           CLOSE GF.
           CALL "G85BF1013N".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1013N.
       PROCEDURE DIVISION.
       N-1.
           OPEN INPUT GF.
           READ GF.
           READ GF.
           CLOSE GF.
           OPEN INPUT GG.
           READ GG.
           READ GG.
           CLOSE GG.
           EXIT PROGRAM.
       END PROGRAM G85BF1013N.
       END PROGRAM G85BF1013M.
       END PROGRAM G85BF1013.
      *>--- test
      *> id: 1985-SR-X_5_5_3-1
      *> rules: [1985-SR-X.5.5.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:X.5.5.3 SR1 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
           SELECT F2 ASSIGN TO DISK2.
           SELECT F3 ASSIGN TO DISK3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2 LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       FD  F3 LABEL RECORDS ARE STANDARD.
       01  R3 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1 F2.
       ERR-PARA.
           DISPLAY "USE F1 F2".
       EXT-SEC SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       EXT-PARA.
           DISPLAY "USE EXTEND".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
           READ F1.
           READ F2.
           CLOSE F1 F2.
           DISPLAY "CLOSED".
           OPEN EXTEND F3.
           EXIT PROGRAM.
       END PROGRAM USEMULT.
      *>--- test
      *> id: 1985-SR-X_5_5_3-1-use-85
      *> rules: [1985-SR-X.5.5.3-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.6.4 GR5: "for any file open in the extend mode
      *> or in the process of being opened in the extend mode"
      *> One USE statement names several files and a second names a
      *> mode: F1 and F2 each execute the first procedure (the READ
      *> of an empty file is the at end condition without an AT END
      *> phrase), and the OPEN EXTEND of the absent F3 executes the
      *> mode procedure.
      *> Sibling of the withdrawn 1985-SR-X_5_5_3-1 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEMULTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
           SELECT F2 ASSIGN TO DISK2.
           SELECT F3 ASSIGN TO DISK3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2 LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       FD  F3 LABEL RECORDS ARE STANDARD.
       01  R3 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1 F2.
       ERR-PARA.
           DISPLAY "USE F1 F2".
       EXT-SEC SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       EXT-PARA.
           DISPLAY "USE EXTEND".
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
           READ F1.
           READ F2.
           CLOSE F1 F2.
           DISPLAY "CLOSED".
           OPEN EXTEND F3.
           DISPLAY "UNREACHED".
           STOP RUN.
