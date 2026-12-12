      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-proc-div-using-duplicate-85
      *> rules: [1985-SR-X.5.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.5.1 (cite.py: OK): "A particular user-defined word may not appear more than once as data-name-1"
      *> The same data-name twice as data-name-1: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP" USING W-A W-B.
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       PROCEDURE DIVISION USING LK-A LK-A.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: pb5924-proc-div-using-level-05-85
      *> rules: [1985-SR-X.5.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.5.1 (cite.py: OK): "Data-name-1 must be defined as a level 01 entry or a level 77 entry in the Linkage Section"
      *> data-name-1 a level-05 Linkage item: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP" USING W-A W-B.
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-G.
           05  LK-G1 PIC X(4).
       PROCEDURE DIVISION USING LK-A LK-G1.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: pb5924-proc-div-using-redefines-85
      *> rules: [1985-SR-X.5.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.5.1 (cite.py: OK): "The data description entry for data-name-1 must not contain a REDEFINES clause"
      *> data-name-1 whose entry contains a REDEFINES clause: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP" USING W-A W-B.
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-B REDEFINES LK-A PIC X(4).
       PROCEDURE DIVISION USING LK-A LK-B.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: pb5924-proc-div-using-working-storage-85
      *> rules: [1985-SR-X.5.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.5.1 (cite.py: OK): "Data-name-1 must be defined as a level 01 entry or a level 77 entry in the Linkage Section"
      *> data-name-1 defined in the Working-Storage Section: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP" USING W-A W-B.
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       PROCEDURE DIVISION USING LK-A WS-Y.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: 1985-SR-X_5_1-p6
      *> rules: [1985-SR-X.5.1-p6]
      *> accept: [85]
      *>---
      *> §1985:X.5.1 p6 (PROCEDURE DIVISION IN THE INTER-PROGRAM
      *> COMMUNICATION MODULE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-16.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X51A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X VALUE "1".
       01 A2 PIC X VALUE "2".
       01 A3 PIC X VALUE "3".
       01 A4 PIC X VALUE "4".
       01 A5 PIC X VALUE "5".
       01 A6 PIC X VALUE "6".
       PROCEDURE DIVISION.
       P-1.
           CALL "X51B" USING A1 A2 A3 A4 A5 A6.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X51B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X.
       01 L2 PIC X.
       01 L3 PIC X.
       01 L4 PIC X.
       01 L5 PIC X.
       01 L6 PIC X.
       PROCEDURE DIVISION USING L1 L2 L3 L4 L5 L6.
       P-1.
           DISPLAY "ARGS=" L1 L2 L3 L4 L5 L6.
           EXIT PROGRAM.
       END PROGRAM X51B.
       END PROGRAM X51A.
