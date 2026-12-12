      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_1_3_2-p1
      *> rules: [1985-GR-X.1.3.2-p1, 1985-GR-X.1.3.4-p1, 1985-GR-X.1.3.4-p2, 1985-GR-X.1.3.4-p3, 1985-GR-X.1.3.4-p5, 1985-GR-X.1.3.4-p6, 1985-GR-X.1.3.4-p7]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.2 p1; §1985:X.1.3.4 p1; §1985:X.1.3.4 p2;
      *> §1985:X.1.3.4 p3; §1985:X.1.3.4 p5; §1985:X.1.3.4 p6;
      *> §1985:X.1.3.4 p7 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 probe 2: external and internal objects, at 85.
      * X.1.3.4: an EXTERNAL record or file connector is one object
      * for the run unit, shared by every program that describes it
      * (separate descriptions, same object); data subordinate to an
      * external record or to an EXTERNAL FD is external; data with no
      * EXTERNAL clause is internal to the program describing it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15EXA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S15XF.DAT" ORGANIZATION IS SEQUENTIAL.
           SELECT IF1 ASSIGN TO "S15IA.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XF EXTERNAL.
       01  XREC.
           05  XREC-A  PIC X(4).
       FD  IF1.
       01  IREC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  XD EXTERNAL.
           05  XD-A    PIC X(4).
           05  XD-B    PIC 9(4).
       01  INT1        PIC X(4) VALUE "AAAA".
       01  XD-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ONE " TO XD-A.
           MOVE 1 TO XD-B.
           OPEN OUTPUT XF.
           MOVE "SHAR" TO XREC-A.
           MOVE "AAAA" TO IREC.
           CALL "S15EXB".
           MOVE XD-B TO XD-B-E
           DISPLAY "A-XD=" XD-A XD-B-E " A-INT1=" INT1 " A-IREC=" IREC.
           MOVE "AREC" TO XREC-A.
           WRITE XREC.
           CLOSE XF.
           OPEN INPUT XF.
           READ XF AT END
           DISPLAY "A-EOF".
           DISPLAY "A-READ1=" XREC-A.
           READ XF AT END
           DISPLAY "A-EOF".
           DISPLAY "A-READ2=" XREC-A.
           CLOSE XF.
           CALL "S15EXC".
           EXIT PROGRAM.
       END PROGRAM S15EXA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15EXB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S15XF.DAT" ORGANIZATION IS SEQUENTIAL.
           SELECT IF1 ASSIGN TO "S15IB.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XF EXTERNAL.
       01  XREC        PIC X(4).
       FD  IF1.
       01  IREC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  XD EXTERNAL PIC X(8).
       01  INT1        PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "B-XD=" XD " B-XREC=" XREC.
           MOVE "ZZZZ" TO IREC.
           MOVE "TWO 0002" TO XD.
           MOVE "ZZZZ" TO INT1.
           MOVE "BREC" TO XREC.
           WRITE XREC.
           EXIT PROGRAM.
       END PROGRAM S15EXB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15EXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XD EXTERNAL.
           05  XD-ALL  PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "C-XD=" XD-ALL.
           CALL "S15EXD".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15EXD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XD EXTERNAL PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "D-XD=" XD.
           EXIT PROGRAM.
       END PROGRAM S15EXD.
       END PROGRAM S15EXC.
      *>--- test
      *> id: 1985-GR-X_1_3_3-p1
      *> rules: [1985-GR-X.1.3.3-p1, 1985-GR-X.1.3.3-p4, 1985-GR-X.1.3.8-L5.2, 1985-GR-X.1.3.8-L5.3, 1985-GR-X.1.3.8-L5.4, 1985-GR-X.1.3.8-L5.6, 1985-SR-X.1.3.8-L4.1, 1985-SR-X.1.3.8-L4.2, 1985-SR-X.1.3.8-L4.3, 1985-SR-X.1.3.8-L4.4, 1985-SR-X.1.3.8-L4.5, 1985-SR-X.1.3.8-p5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test DISPLAYs UPON a
      *> mnemonic-name, a hardware device the implementor defines ("The
      *> implementor will define, for each hardware device, the size of
      *> a data transfer", §1985:VI.6.10.4 GR2), not the standard
      *> display device. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:X.1.3.3 p1; §1985:X.1.3.3 p4; §1985:X.1.3.8 GRL5.2;
      *> §1985:X.1.3.8 GRL5.3; §1985:X.1.3.8 GRL5.4; §1985:X.1.3.8
      *> GRL5.6; §1985:X.1.3.8 SRL4.1; §1985:X.1.3.8 SRL4.2;
      *> §1985:X.1.3.8 SRL4.3; §1985:X.1.3.8 SRL4.4; §1985:X.1.3.8
      *> SRL4.5; §1985:X.1.3.8 p5 (LANGUAGE CONCEPTS). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 probe 1: global and local names, nested programs, at 85.
      * X.1.3.3 / X.1.3.8: a GLOBAL name (file, record, data-name,
      * condition-name, index-name) is reachable from contained
      * programs; a local name is not; identical user-defined words
      * in different programs name each program's own object;
      * Configuration Section names reach contained programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15OUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           UPSI-7 ON STATUS IS U7-ON OFF STATUS IS U7-OFF
           CONSOLE IS CON-DEV
           ALPHABET ALPH IS STANDARD-1
           SYMBOLIC CHARACTERS STAR IS 43
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "S15GF.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  GF GLOBAL.
       01  GREC.
           05  GREC-A  PIC X(3).
       WORKING-STORAGE SECTION.
       01  GD GLOBAL.
           05  GS      PIC X VALUE "Y".
               88  GC  VALUE "Y".
           05  GT      PIC X OCCURS 3 INDEXED BY GX.
       01  GR2 GLOBAL  PIC X(5) VALUE "GLOB2".
       01  DUP GLOBAL  PIC X(5) VALUE "OUTER".
       01  LD          PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO GT (1).
           MOVE "B" TO GT (2).
           MOVE "C" TO GT (3).
           CALL "S15IN1".
           DISPLAY "OUT-PARA:" WITH NO ADVANCING.
           PERFORM SAME-P.
           DISPLAY "OUT-GX=" GT (GX).
           OPEN INPUT GF.
           READ GF AT END DISPLAY "OUT-EOF".
           DISPLAY "OUT-GREC=" GREC-A.
           CLOSE GF.
           DISPLAY "OUT-LD=" LD.
           EXIT PROGRAM.
       SAME-P.
           DISPLAY "OUTER-SAME-P".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15IN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP         PIC X(5) VALUE "INNER".
       01  W           PIC X VALUE "C".
       01  SRC         PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           IF GC DISPLAY "IN1-GC=Y" ELSE DISPLAY "IN1-GC=N".
           DISPLAY "IN1-GS=" GS " GR2=" GR2.
           DISPLAY "IN1-DUP=" DUP.
           SET GX TO 2.
           OPEN OUTPUT GF.
           MOVE "XYZ" TO GREC-A.
           WRITE GREC.
           CLOSE GF.
           IF U7-ON DISPLAY "IN1-U7=ON" ELSE DISPLAY "IN1-U7=OFF".
           IF W IS HEXDIG DISPLAY "IN1-HEX=YES"
               ELSE DISPLAY "IN1-HEX=NO".
           DISPLAY "IN1-CON" UPON CON-DEV.
           MOVE STAR TO SRC.
           DISPLAY "IN1-STAR=" SRC.
           DISPLAY "IN1-PARA:" WITH NO ADVANCING.
           PERFORM SAME-P.
           CALL "S15IN2".
           EXIT PROGRAM.
       SAME-P.
           DISPLAY "INNER-SAME-P".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15IN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "S15SF.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SREC.
           05  SK      PIC X.
       WORKING-STORAGE SECTION.
       01  OUTS        PIC X(3) VALUE SPACES.
       01  N           PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "IN2-DUP=" DUP.
           IF GC DISPLAY "IN2-GC=Y" ELSE DISPLAY "IN2-GC=N".
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS ALPH
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "IN2-SORT=" OUTS.
           EXIT PROGRAM.
       IN-P.
           MOVE "c" TO SK. RELEASE SREC.
           MOVE "A" TO SK. RELEASE SREC.
           MOVE "b" TO SK. RELEASE SREC.
       OUT-P.
           PERFORM 3 TIMES
               RETURN SF AT END DISPLAY "EOF"
               END-RETURN
               ADD 1 TO N
               MOVE SK TO OUTS (N:1)
           END-PERFORM.
       END PROGRAM S15IN2.
       END PROGRAM S15IN1.
       END PROGRAM S15OUT.
      *>--- test
      *> id: 1985-GR-X_1_3_3-p6
      *> rules: [1985-GR-X.1.3.3-p6, 1985-GR-X.1.3.8-L5.1]
      *> portable: unverified
      *>---
      *> §1985:X.1.3.3 p6; §1985:X.1.3.8 GRL5.1 (LANGUAGE CONCEPTS). A
      *> refusal: the rule forbids line 32 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL1639 there; a compiler that
      *> accepts it fails. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-15.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-15 family q: a contained program tests a condition-name of a local item
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "S15RPF.TXT".
           SELECT LF ASSIGN TO "S15LF.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       FD  LF.
       01  LREC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  LC          PIC X VALUE "Y".
           88  LC-Y    VALUE "Y".
       REPORT SECTION.
       RD  RPT GLOBAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "DETAIL".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPF.
           CALL "S15QIN".
           CLOSE RPF.
           DISPLAY "Q-DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15QIN.
       PROCEDURE DIVISION.
       MAIN-P.
           IF LC-Y DISPLAY "Y" END-IF.
           EXIT PROGRAM.
       END PROGRAM S15QIN.
       END PROGRAM S15Q.
      *>--- test
      *> id: 1985-GR-X_1_3_4-p4
      *> rules: [1985-GR-X.1.3.4-p4]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.4 p4 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 probe 7: X.1.3.4 p4 at 85: external objects may have
      * global or local names. XG is EXTERNAL GLOBAL (a contained
      * program uses it undescribed); XL is EXTERNAL only (local: the
      * contained program must describe it to reach it); the FD XGF is
      * EXTERNAL GLOBAL. Refusal twin: x01_external_local_name.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15XG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XGF ASSIGN TO "S15XGF.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XGF EXTERNAL GLOBAL.
       01  XGREC       PIC X(4).
       WORKING-STORAGE SECTION.
       01  XG EXTERNAL GLOBAL PIC X(4).
       01  XL EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "GGGG" TO XG.
           MOVE "LLLL" TO XL.
           CALL "S15XGI".
           DISPLAY "OUT-XG=" XG " OUT-XL=" XL.
           OPEN INPUT XGF.
           READ XGF AT END DISPLAY "OUT-EOF".
           DISPLAY "OUT-XGREC=" XGREC.
           CLOSE XGF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15XGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XL EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "IN-XG=" XG " IN-XL=" XL.
           MOVE "gggg" TO XG.
           MOVE "llll" TO XL.
           OPEN OUTPUT XGF.
           MOVE "WREC" TO XGREC.
           WRITE XGREC.
           CLOSE XGF.
           EXIT PROGRAM.
       END PROGRAM S15XGI.
       END PROGRAM S15XG.
      *>--- test
      *> id: 1985-GR-X_1_3_4-p8
      *> rules: [1985-GR-X.1.3.4-p8, 1985-GR-X.1.3.5-p1]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.4 p8; §1985:X.1.3.5 p1 (LANGUAGE CONCEPTS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 probe 3: common and initial programs; Linkage data, at 85.
      * X.1.3.5: a program may have none, one, or both of the common
      * and initial attributes; S15SIB reaches the common ones. X.1.3.4: Linkage Section data is
      * internal to its program; CALL USING associates it with the
      * caller's data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG         PIC X(4) VALUE "CALR".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S15SIB".
           CALL "S15SIB".
           CALL "S15INIT".
           CALL "S15INIT".
           CALL "S15NONE" USING ARG.
           DISPLAY "CALLER-ARG=" ARG.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15SIB.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S15BOTH".
           CALL "S15COM".
           EXIT PROGRAM.
       END PROGRAM S15SIB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15BOTH IS COMMON INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N           PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "BOTH-N=" N-E.
           EXIT PROGRAM.
       END PROGRAM S15BOTH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15COM IS COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N           PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "COM-N=" N-E.
           EXIT PROGRAM.
       END PROGRAM S15COM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15INIT IS INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N           PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "INIT-N=" N-E.
           EXIT PROGRAM.
       END PROGRAM S15INIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15NONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N           PIC 9 VALUE 0.
       01  N-E PIC X.
       LINKAGE SECTION.
       01  LK          PIC X(4).
       PROCEDURE DIVISION USING LK.
       MAIN-P.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "NONE-N=" N-E " LK=" LK.
           MOVE "CHGD" TO LK.
           EXIT PROGRAM.
       END PROGRAM S15NONE.
       END PROGRAM S15CI.
      *>--- test
      *> id: g85_bf31_04
      *> rules: [1985-GR-X.1.3.6-1]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.6 GR1 - "The data content of an external data
      *> record may be referenced from any program provided that
      *> program has described that data record." MAIN, A and B each
      *> describe external BF31-SHARE (7 characters, X.4.5.4 GR2), each
      *> with its own subordinate names; B describes it as one PIC
      *> X(7). MAIN sets MAIN/100; A must see "MAIN 100" and sets
      *> SUBA/101; MAIN then sees "SUBA 101"; B sees "SUBA101" and sets
      *> SUBB200; MAIN sees "SUBB 200". A private copy per program
      *> would leave A seeing spaces/zero and MAIN unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3104.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-SHARE EXTERNAL.
           05  BF31-MAIN-A PIC X(4).
           05  BF31-MAIN-N PIC 9(3).
       01  BF31-MAIN-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "MAIN" TO BF31-MAIN-A.
           MOVE 100 TO BF31-MAIN-N.
           CALL "G85BF3104A".
           MOVE BF31-MAIN-N TO BF31-MAIN-N-E
           DISPLAY "MAIN SEES " BF31-MAIN-A " " BF31-MAIN-N-E.
           CALL "G85BF3104B".
           MOVE BF31-MAIN-N TO BF31-MAIN-N-E
           DISPLAY "MAIN SEES " BF31-MAIN-A " " BF31-MAIN-N-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3104A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-SHARE EXTERNAL.
           05  BF31-A-TEXT PIC X(4).
           05  BF31-A-NUM  PIC 9(3).
       01  BF31-A-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       A-PARA.
           MOVE BF31-A-NUM TO BF31-A-NUM-E
           DISPLAY "A SEES " BF31-A-TEXT " " BF31-A-NUM-E.
           MOVE "SUBA" TO BF31-A-TEXT.
           ADD 1 TO BF31-A-NUM.
           EXIT PROGRAM.
       END PROGRAM G85BF3104A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3104B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-SHARE EXTERNAL PIC X(7).
       PROCEDURE DIVISION.
       B-PARA.
           DISPLAY "B SEES " BF31-SHARE.
           MOVE "SUBB200" TO BF31-SHARE.
           EXIT PROGRAM.
       END PROGRAM G85BF3104B.
       END PROGRAM G85BF3104.
      *>--- test
      *> id: g85_bf32_01
      *> rules: [1985-GR-X.1.3.6-3]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.6 GR3 - a parameter passed by reference
      *> establishes a common data item: the called program refers to
      *> the caller's items under different identifiers (LX, LY, LG).
      *> Leg 1 (line S) fails if the called program does not see the
      *> caller's values; leg 2 (line M) fails if a store made by the
      *> called program through its own identifier is not seen by the
      *> caller, i.e. the item is not common (a copy was passed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3201.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WA  PIC X(4) VALUE "AAAA".
       01  WN  PIC 9(3) VALUE 12.
       01  WR.
           05  WR1 PIC X(2) VALUE "RR".
           05  WR2 PIC 9(2) VALUE 5.
       01  WN-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           CALL "BF32S01" USING WA WN WR.
           MOVE WN TO WN-E
           DISPLAY "M WA=" WA " WN=" WN-E " WR=" WR.
           EXIT PROGRAM.
       END PROGRAM G85BF3201.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF32S01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LY-E PIC ZZ9.
       01  LG2-E PIC Z9.
       LINKAGE SECTION.
       01  LX  PIC X(4).
       01  LY  PIC 9(3).
       01  LG.
           05  LG1 PIC X(2).
           05  LG2 PIC 9(2).
       PROCEDURE DIVISION USING LX LY LG.
       S1.
           MOVE LY TO LY-E
           MOVE LG2 TO LG2-E
           DISPLAY "S LX=" LX " LY=" LY-E " LG1=" LG1 " LG2=" LG2-E.
           MOVE "XNEW" TO LX.
           ADD 1 TO LY.
           MOVE "GG" TO LG1.
           ADD 10 TO LG2.
           EXIT PROGRAM.
       END PROGRAM BF32S01.
      *>--- test
      *> id: g85_bf24_04
      *> rules: [1985-GR-X.1.3.7-1]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.7 GR1 - "An external file connector may be
      *> referenced from any program which describes that file
      *> connector." Three programs describe the EXTERNAL sequential
      *> file EF: G85BF2404 and its contained G85BF2404A and
      *> G85BF2404B. Each statement below works on the ONE connector,
      *> whichever program executes it:
      *>   G85BF2404A OPENs OUTPUT and WRITEs SUBOPEN-01;
      *>   G85BF2404 (which never opened EF itself) WRITEs MAINWRT-02
      *>   and CLOSEs the connector, then OPENs INPUT and READs
      *>   MAIN-R1=SUBOPEN-01;
      *>   G85BF2404B READs the NEXT record on that same connector,
      *>   SUB-R2=MAINWRT-02 (the CALL does not reposition it,
      *>   §1985:X.5.2.4 GR8), then its second READ hits the end of
      *>   file: SUB-EOF;
      *>   G85BF2404 CLOSEs it.
      *> A connector private to each program fails at once: the
      *> caller's WRITE would reference a file not in an open mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2404.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "g85bf2404.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "G85BF2404A".
           MOVE "MAINWRT-02" TO EF-REC.
           WRITE EF-REC.
           CLOSE EF.
           OPEN INPUT EF.
           READ EF AT END DISPLAY "MAIN-EOF".
           DISPLAY "MAIN-R1=" EF-REC.
           CALL "G85BF2404B".
           CLOSE EF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2404A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "g85bf2404.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC PIC X(10).
       PROCEDURE DIVISION.
       A-PARA.
           OPEN OUTPUT EF.
           MOVE "SUBOPEN-01" TO EF-REC.
           WRITE EF-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2404A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2404B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "g85bf2404.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC PIC X(10).
       PROCEDURE DIVISION.
       B-PARA.
           READ EF AT END DISPLAY "SUB-EOF-EARLY".
           DISPLAY "SUB-R2=" EF-REC.
           READ EF AT END DISPLAY "SUB-EOF".
           EXIT PROGRAM.
       END PROGRAM G85BF2404B.
       END PROGRAM G85BF2404.
      *>--- test
      *> id: 1985-GR-X_1_3_8-L5_5
      *> rules: [1985-GR-X.1.3.8-L5.5, 1985-GR-X.1.3.8-p6]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8 GRL5.5; §1985:X.1.3.8 p6 (LANGUAGE CONCEPTS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 probe 5: program-name conventions (X.1.3.8.1) at 85. A
      * directly contained program without COMMON is reachable only
      * from its container; with COMMON, also from its siblings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15PN.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S15PLAIN"
               ON OVERFLOW DISPLAY "PN-PLAIN-FROM-CONTAINER=MISSING"
           END-CALL.
           CALL "S15SIB".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15SIB.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S15PLAIN"
               ON OVERFLOW DISPLAY "SIB-PLAIN=NOT-REACHABLE"
           END-CALL.
           CALL "S15COMN"
               ON OVERFLOW DISPLAY "SIB-COMMON=MISSING"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM S15SIB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15PLAIN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PLAIN-RAN".
           EXIT PROGRAM.
       END PROGRAM S15PLAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15COMN IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMMON-RAN".
           EXIT PROGRAM.
       END PROGRAM S15COMN.
       END PROGRAM S15PN.
      *>--- test
      *> id: 1985-GR-X_1_3_8-L5_7
      *> rules: [1985-GR-X.1.3.8-L5.7]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8 GRL5.7 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 family q: control: a GLOBAL report-name used by a contained program
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "S15RPF.TXT".
           SELECT LF ASSIGN TO "S15LF.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       FD  LF.
       01  LREC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  LC          PIC X VALUE "Y".
           88  LC-Y    VALUE "Y".
       REPORT SECTION.
       RD  RPT GLOBAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "DETAIL".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPF.
           CALL "S15QIN".
           CLOSE RPF.
           DISPLAY "Q-DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15QIN.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           DISPLAY "QIN-REPORT-OK".
           EXIT PROGRAM.
       END PROGRAM S15QIN.
       END PROGRAM S15Q.
      *>--- test
      *> id: 1985-GR-X_1_3_8-p1
      *> rules: [1985-GR-X.1.3.8-p1]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8 p1 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 probe 6: X.1.3.8 p1 at 85: a contained program reuses the
      * user-defined word of a container's GLOBAL data-name as its own
      * paragraph-name, and a container paragraph-name as its own
      * data-name; each reference is to the object its program
      * describes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15DW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SAMEW GLOBAL PIC X(5) VALUE "GDATA".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S15DWI".
           PERFORM OPARA.
           DISPLAY "OUT-SAMEW=" SAMEW.
           EXIT PROGRAM.
       OPARA.
           DISPLAY "OUT-OPARA".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15DWI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OPARA       PIC X(5) VALUE "IDATA".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM SAMEW.
           DISPLAY "IN-OPARA=" OPARA.
           EXIT PROGRAM.
       SAMEW.
           DISPLAY "IN-SAMEW-PARA".
       END PROGRAM S15DWI.
       END PROGRAM S15DW.
      *>--- test
      *> id: 1985-SR-X_1_3_3-p3
      *> rules: [1985-SR-X.1.3.3-p3]
      *> portable: unverified
      *>---
      *> §1985:X.1.3.3 p3 (LANGUAGE CONCEPTS). A refusal: the rule
      *> forbids line 44 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-15.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-15 refusal family r: inner references the container LOCAL data-name LD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           UPSI-7 ON STATUS IS U7-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LD          PIC X(5) VALUE "LOCAL".
       01  GD GLOBAL   PIC X(5) VALUE "GLOBL".
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC.
           05  CDIN-K  PIC X.
               88  CDIN-C VALUE "Y".
           05  FILLER  PIC X(86).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-P.
           MOVE "N" TO CDIN-K.
           IF CDIN-C DISPLAY "OUT-CDIN-C" END-IF.
           MOVE "Q" TO IN-QUEUE.
           DISPLAY "OUT-CTL" GD.
           CALL "S15RIN".
           STOP RUN.
       OUT-SEC SECTION.
       OUT-ONLY-P.
           DISPLAY "OUT-ONLY-P".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15RIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W           PIC X(87) VALUE SPACES.
       PROCEDURE DIVISION.
       IN-SEC SECTION.
       IN-P.
           MOVE LD TO W.
           DISPLAY "IN-W=" W (1:5).
           EXIT PROGRAM.
       IN2-SEC SECTION.
       IN-ONLY-P.
           DISPLAY "IN-ONLY-P".
       END PROGRAM S15RIN.
       END PROGRAM S15R.
