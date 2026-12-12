      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_1_1-p1
      *> rules: [1985-GR-VI.1.1-p1, 1985-GR-VI.1.2-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.1.1 p1; §1985:VI.1.2 p1 (INTRODUCTION TO THE NUCLEUS
      *> MODULE). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-08.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-VI.1.1-p1 / GR-VI.1.2-p1: the Nucleus level 1 verbs,
      * a three-dimensional fixed table and the debugging switch with
      * a debugging line. Expect: 06 D 3 8 2 4 X Z
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUCL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WISEOWL WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 T1 OCCURS 2.
             03 T2 OCCURS 2.
                04 T3 OCCURS 2 PIC 9.
       01 N PIC 99 VALUE 0.
       01 M PIC 9.
       01 D PIC 9(6).
       01 X PIC X VALUE "X".
       01  N-E PIC Z9.
       01  M-E PIC X.
       PROCEDURE DIVISION.
       P0.
           ACCEPT D FROM DATE.
           MOVE 6 TO T3 (2, 2, 2).
           ADD T3 (2, 2, 2) TO N.
           MOVE N TO N-E
           DISPLAY N-E WITH NO ADVANCING.
      D    DISPLAY " D" WITH NO ADVANCING.
           MOVE 6 TO M.
           DIVIDE 2 INTO M.
           MOVE M TO M-E
           DISPLAY " " M-E WITH NO ADVANCING.
           MULTIPLY 2 BY M GIVING N.
           SUBTRACT 4 FROM N GIVING M.
           MOVE 8 TO M.
           MOVE M TO M-E
           DISPLAY " " M-E WITH NO ADVANCING.
           PERFORM P2.
           ALTER P3 TO PROCEED TO P5.
           GO TO P3.
       P2.
           SUBTRACT 6 FROM M.
           MOVE M TO M-E
           DISPLAY " " M-E WITH NO ADVANCING.
       P3.
           GO TO P4.
       P4.
           DISPLAY " WRONG".
           EXIT PROGRAM.
       P5.
           MULTIPLY 2 BY M.
           IF M = 4 DISPLAY " 4" WITH NO ADVANCING
           ELSE DISPLAY " WRONG".
           CONTINUE.
           PERFORM P6.
           EXIT PROGRAM.
       P6.
           DISPLAY " " X " Z".
       P7.
           EXIT.
       END PROGRAM NUCL1.
      *>--- test
      *> id: 1985-GR-VI_1_2-p2
      *> rules: [1985-GR-VI.1.2-p2]
      *> accept: [85]
      *>---
      *> §1985:VI.1.2 p2 (INTRODUCTION TO THE NUCLEUS MODULE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-08.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-VI.1.2-p2: Nucleus level 2 statements, qualification,
      * a seven-dimensional table. Expect: 0 7 B 3 AXC 3 AB-CD 7 OK
      * (K is shown through K-E1 PIC Z9, so 07 reads " 7").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUCL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T7.
        02 A1 OCCURS 2.
         03 A2 OCCURS 2.
          04 A3 OCCURS 2.
           05 A4 OCCURS 2.
            06 A5 OCCURS 2.
             07 A6 OCCURS 2.
              08 A7 OCCURS 2 PIC 9.
       01 G1.
          02 K PIC 99.
       01 G2.
          02 K PIC 99.
       01 S PIC X(3) VALUE "ABC".
       01 S2 PIC X(5).
       01 P1X PIC X(2).
       01 P2X PIC X(2).
       01 C PIC 9.
       01 TB.
          02 E OCCURS 3 INDEXED BY I PIC X.
       01  K-E1 PIC Z9.
       01  C-E PIC X.
       01  A7-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE T7.
           COMPUTE K OF G1 = 2 + 5.
           MOVE 7 TO A7 (2, 2, 2, 2, 2, 2, 2).
           MOVE A7 (2, 2, 2, 2, 2, 2, 2) TO K IN G2.
           IF K OF G1 = K OF G2
           MOVE K OF G1 TO K-E1
           DISPLAY "0" K-E1 WITH NO ADVANCING.
           EVALUATE TRUE
             WHEN K OF G1 > 5 DISPLAY " B" WITH NO ADVANCING
             WHEN OTHER DISPLAY " WRONG" WITH NO ADVANCING
           END-EVALUATE.
           MOVE "ZBY" TO TB.
           SET I TO 1.
           SEARCH E WHEN E (I) = "Y" SET C TO I
           MOVE C TO C-E
           DISPLAY " " C-E
                    WITH NO ADVANCING
           END-SEARCH.
           INSPECT S REPLACING ALL "B" BY "X".
           DISPLAY " " S WITH NO ADVANCING.
           MOVE 0 TO C.
           INSPECT S TALLYING C FOR CHARACTERS.
           MOVE C TO C-E
           DISPLAY " " C-E WITH NO ADVANCING.
           STRING "AB" DELIMITED BY SIZE "-" DELIMITED BY SIZE
                  "CD" DELIMITED BY SIZE INTO S2.
           DISPLAY " " S2 WITH NO ADVANCING.
           UNSTRING S2 DELIMITED BY "-" INTO P1X P2X.
           IF P1X = "AB" AND P2X = "CD"
              MOVE A7 (2, 2, 2, 2, 2, 2, 2) TO A7-E1
              DISPLAY " " A7-E1 " OK"
           ELSE DISPLAY " WRONG".
           EXIT PROGRAM.
       END PROGRAM NUCL2.
