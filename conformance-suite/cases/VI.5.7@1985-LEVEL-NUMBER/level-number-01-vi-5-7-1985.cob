      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_5_7_1-p1
      *> rules: [1985-GR-VI.5.7.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.7.1 p1 (LEVEL-NUMBER). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: level-number 77 identifying a linkage item
      * (VI.5.7.1) in a contained program called BY REFERENCE.
      * Expect: accepted, DISPLAYs 08.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09LNK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  N PIC 99 VALUE 7.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           CALL "S09SUB" USING N.
           MOVE N TO N-E
           DISPLAY N-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       77  L PIC 99.
       PROCEDURE DIVISION USING L.
       P1.
           ADD 1 TO L.
           EXIT PROGRAM.
       END PROGRAM S09SUB.
       END PROGRAM S09LNK.
      *>--- test
      *> id: 1985-GR-VI_5_7_4-2
      *> rules: [1985-GR-VI.5.7.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.7.4 GR2 (LEVEL-NUMBER). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-COUNT PIC 9 VALUE 5.
       01  WS-REC.
           05  WS-CODE PIC 9 VALUE 1.
               88  CODE-ONE VALUE 1.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF CODE-ONE DISPLAY "CODE-ONE TRUE".
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E.
           EXIT PROGRAM.
       END PROGRAM LVLTST.
      *>--- test
      *> id: g85_bf10_02
      *> rules: [1985-GR-VI.5.7.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.5.7.4 GR3 - "Multiple level 01 entries subordinate to any
      *> given level indicator other than the level indicator RD ... represent
      *> implicit redefinitions of the same area." Two 01 records under one SD.
      *>   SK=CC         : SR-A is moved, the key field SK of SR-B reads it.
      *>   K=AA V=11 ... : records RELEASEd through SR-A are sorted on SK (a
      *>                   field of SR-B) and RETURNed through SR-B's fields.
      *> Each leg fails if the two 01 entries of the SD get separate storage.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1002.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "bf1002.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR-A                    PIC X(4).
       01  SR-B.
           05  SK                  PIC X(2).
           05  SV                  PIC X(2).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       M1.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           EXIT PROGRAM.
       IN-S SECTION.
       I1.
           MOVE "CC33" TO SR-A.
           DISPLAY "SK=" SK.
           RELEASE SR-A.
           MOVE "AA11" TO SR-A.
           RELEASE SR-A.
           MOVE "BB22" TO SR-A.
           RELEASE SR-A.
       OUT-S SECTION.
       O1.
           RETURN SF AT END GO TO O9.
           DISPLAY "K=" SK " V=" SV.
           GO TO O1.
       O9.
           EXIT.
       END PROGRAM G85BF1002.
      *>--- test
      *> id: 1985-SR-VI_5_7_3-1
      *> rules: [1985-SR-VI.5.7.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.7.3 SR1 (LEVEL-NUMBER): "A level-number is
      *> required as the first element in each data description
      *> entry." A refusal: line 000600 below is a data description
      *> entry that begins with its data-name and has no
      *> level-number, so the rule forbids it, and a compiler that
      *> accepts the program fails. Line 000500 is the same kind of
      *> entry with its level-number and is legal, so the missing
      *> level-number is the only fault. Written by hand in 1985
      *> reference format: the free-form case of the 2023 rule this
      *> row is kept by cannot be converted (kb/Work PB5754).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LVLMIS.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 77  V PIC X(4) VALUE "ABCD".
000600 W PIC X(3).
000700 PROCEDURE DIVISION.
000800 P1.
000900     DISPLAY V.
001000     STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_5_7_3-2
      *> rules: [1985-SR-VI.5.7.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.5.7.3 SR2 (LEVEL-NUMBER). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL1746 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LVLTST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F1 ASSIGN TO DISK1.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  F1 LABEL RECORDS ARE STANDARD.
001000 01  R1 PIC X(10).
001100 77  R2 PIC X(10).
001200 PROCEDURE DIVISION.
001300 P1.
001400     DISPLAY "OK".
001500     STOP RUN.
