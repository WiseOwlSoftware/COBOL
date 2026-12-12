      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-linkage-77-filler-85
      *> rules: [1985-SR-X.4.1.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.4.1.1 (cite.py: OK): "The following data clauses are required in each data description entry"
      *> A level-77 Linkage entry named FILLER has no data-name: refused.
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
       77  LK-A PIC X(4).
       77  FILLER PIC X(4).
       PROCEDURE DIVISION USING LK-A.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: pb5924-linkage-77-no-name-85
      *> rules: [1985-SR-X.4.1.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.4.1.1 (cite.py: OK): "The following data clauses are required in each data description entry"
      *> A level-77 Linkage entry with no data-name at all: refused.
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
       77  LK-A PIC X(4).
       77  PIC X(4).
       PROCEDURE DIVISION USING LK-A.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: pb5924-linkage-77-no-picture-85
      *> rules: [1985-SR-X.4.1.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.4.1.1 (cite.py: OK): "The following data clauses are required in each data description entry"
      *> A level-77 Linkage item with neither a PICTURE clause nor USAGE IS INDEX is refused.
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
       77  LK-A PIC X(4).
       77  LK-B.
       PROCEDURE DIVISION USING LK-A LK-B.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: pb5924-linkage-77-required-clauses-85
      *> rules: [1985-SR-X.4.1.1-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:X.4.1.1 (cite.py: OK): "The following data clauses are required in each data description entry"
      *> Level-77 Linkage items with a data-name and a PICTURE clause or USAGE IS INDEX receive the caller's
      *> values: 123 and the index for occurrence 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W-N PIC 9(3) VALUE 123.
       77  W-I USAGE IS INDEX.
       01  W-TBL.
           05  W-EL PIC X OCCURS 9 TIMES INDEXED BY W-IX.
       PROCEDURE DIVISION.
       P1.
           SET W-IX TO 7.
           SET W-I TO W-IX.
           CALL "SUBP" USING W-N W-I.
           EXIT PROGRAM.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-K PIC 9(3).
       01  S-TBL.
           05  S-EL PIC X OCCURS 9 TIMES INDEXED BY S-IX.
       01  LK-N-E PIC ZZ9.
       01  WS-K-E PIC ZZ9.
       LINKAGE SECTION.
       77  LK-N PIC 9(3).
       77  LK-I USAGE IS INDEX.
       PROCEDURE DIVISION USING LK-N LK-I.
       P2.
           SET S-IX TO LK-I.
           SET WS-K TO S-IX.
           MOVE LK-N TO LK-N-E
           MOVE WS-K TO WS-K-E
           DISPLAY LK-N-E " " WS-K-E.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: 1985-SR-X_4_1_1-p3
      *> rules: [1985-SR-X.4.1.1-p3]
      *> accept: [85]
      *>---
      *> §1985:X.4.1.1 p3 (LINKAGE SECTION). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-16.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X411A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 W-C PIC S9(4) COMP SYNC VALUE -12.
       77 W-J PIC X(4) JUSTIFIED RIGHT VALUE "AB".
       77 W-Z PIC 9(3) BLANK WHEN ZERO.
       77 W-G PIC S9(3) SIGN LEADING SEPARATE VALUE -7.
       77 W-I USAGE INDEX.
       01 W-T.
          05 W-E PIC X OCCURS 3 INDEXED BY TX.
       PROCEDURE DIVISION.
       P-1.
           MOVE ZERO TO W-Z.
           SET TX TO 2.
           SET W-I TO TX.
           CALL "X411B" USING W-C W-J W-Z W-G W-I W-T.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X411B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-Z-E PIC ZZ9 BLANK WHEN ZERO.
       01  L-G-E PIC +999.
       LINKAGE SECTION.
       77 L-C PIC S9(4) USAGE IS COMPUTATIONAL SYNCHRONIZED.
          88 L-C-NEG VALUE -12.
       77 L-J PIC X(4) JUSTIFIED RIGHT.
       77 L-Z PIC 9(3) BLANK WHEN ZERO.
       77 L-G PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER.
       77 L-I USAGE IS INDEX.
       01 L-T.
          05 L-E PIC X OCCURS 3 INDEXED BY LX.
       PROCEDURE DIVISION USING L-C L-J L-Z L-G L-I L-T.
       P-1.
           IF L-C-NEG
           DISPLAY "L-C NEG".
           DISPLAY "L-J=[" L-J "]".
           MOVE L-Z TO L-Z-E
           DISPLAY "L-Z=[" L-Z-E "]".
           MOVE L-G TO L-G-E
           DISPLAY "L-G=" L-G-E.
           SET LX TO L-I.
           IF LX = 2
           DISPLAY "L-I=2".
           EXIT PROGRAM.
       END PROGRAM X411B.
       END PROGRAM X411A.
      *>--- test
      *> id: pb5924-linkage-77-subdivided-85
      *> rules: [1985-SR-X.4.1.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.4.1.2 (cite.py: OK): "must be grouped into records according to the rules for formation of record descriptions"
      *> Hierarchically related Linkage items not grouped into a record (a 05 under a 77): refused.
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
       77  LK-A PIC X(4).
       77  LK-B PIC X(4).
           05  LK-B1 PIC X(2).
       PROCEDURE DIVISION USING LK-A LK-B.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM SUBP.
