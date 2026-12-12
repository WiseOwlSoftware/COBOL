      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_5_9_2
      *> rules: [1985-FMT-VI.5.9.2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.2 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-A PICTURE IS X(3) VALUE "ABC".
       01  ITEM-B PIC 9(2) VALUE 42.
       01  ITEM-C PICTURE 9(3) VALUE 7.
       01  ITEM-D PIC IS XX VALUE "ZZ".
       01  ITEM-B-E PIC Z9.
       01  ITEM-C-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ITEM-A.
           MOVE ITEM-B TO ITEM-B-E
           DISPLAY ITEM-B-E.
           MOVE ITEM-C TO ITEM-C-E
           DISPLAY ITEM-C-E.
           DISPLAY ITEM-D.
           EXIT PROGRAM.
       END PROGRAM PICTST.
      *>--- test
      *> id: pb5213-picture-is-written-twice-85
      *> rules: [1985-FMT-VI.5.9.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5213 - §1985:VI.5.9.2 prints {PICTURE | PIC} IS
      *> character-string (cite.py --check "§1985:VI.5.9.2"
      *> "PICTURE IS character-string" OK); IS is not underlined, an
      *> optional word written once, so the next word is the string.
      *> §1985:VI.5.9.3 SR2: "A character-string consists of certain
      *> allowable combinations of characters in the COBOL character set
      *> used as symbols" (cite.py --check OK), and I is no PICTURE
      *> symbol, so the character-string IS below is refused at 85. It
      *> fails when the lexer skips every IS before the string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5213TW85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC IS IS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY B.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_5_9_1-p1
      *> rules: [1985-GR-VI.5.9.1-p1, 1985-SR-VI.5.9.6-p1, 1985-SR-VI.5.9.6-p3]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.1 p1; §1985:VI.5.9.6 p1; §1985:VI.5.9.6 p3 (THE
      *> PICTURE CLAUSE). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: PICTURE symbols in their right-of-the-decimal-point
      * uses (VI.5.9.6 precedence chart): Z, *, cs and - floating to the
      * right of the point, P right of V, nonfloating + and - at either
      * end. Expect:
      * [  1.50][      ][**1.50][***.**][ $1.50][ -1.50][1200][.005]
      * (DISPLAY of the P items is implementor-defined, VI.6.10.4 GR1)
      * [1.50-][-1.50]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09PIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  E1 PIC ZZZ.ZZ.
       77  E1Z PIC ZZZ.ZZ.
       77  E2 PIC ***.**.
       77  E2Z PIC ***.**.
       77  E3 PIC $$$.$$.
       77  E4 PIC ---.--.
       77  P1 PIC 99PP.
       77  P2 PIC VPP9.
       77  E5 PIC 9.99+.
       77  E6 PIC -9.99.
       01  P1-E PIC ZZZ9.
       01  P2-E PIC .999.
       PROCEDURE DIVISION.
       P0.
           MOVE 1.5 TO E1.
           MOVE 0 TO E1Z.
           MOVE 1.5 TO E2.
           MOVE 0 TO E2Z.
           MOVE 1.5 TO E3.
           MOVE -1.5 TO E4.
           MOVE 1234 TO P1.
           MOVE .005 TO P2.
           MOVE -1.5 TO E5.
           MOVE -1.5 TO E6.
           MOVE P1 TO P1-E
           MOVE P2 TO P2-E
           DISPLAY "[" E1 "][" E1Z "][" E2 "][" E2Z "][" E3 "][" E4
               "][" P1-E "][" P2-E "]".
           DISPLAY "[" E5 "][" E6 "]".
           EXIT PROGRAM.
       END PROGRAM S09PIC.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-1
      *> rules: [1985-GR-VI.5.9.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.4 GR1 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCAT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ALPHA   PIC AAA VALUE "ABC".
       01  W-NUM     PIC 999 VALUE 123.
       01  W-ALNUM   PIC XXX VALUE "A1B".
       01  W-ALED    PIC XBX.
       01  W-NED     PIC ZZ9.
       01  W-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO W-ALED.
           MOVE 45 TO W-NED.
           DISPLAY W-ALPHA.
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E.
           DISPLAY W-ALNUM.
           DISPLAY W-ALED.
           DISPLAY W-NED.
           EXIT PROGRAM.
       END PROGRAM PICCAT.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-2
      *> rules: [1985-GR-VI.5.9.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.4 GR2 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHA1.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-NAME PICTURE AAAAA VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W-NAME.
           MOVE "WORLD" TO W-NAME.
           DISPLAY W-NAME.
           EXIT PROGRAM.
       END PROGRAM ALPHA1.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-3
      *> rules: [1985-GR-VI.5.9.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.4 GR3 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMPIC.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BIG-GROUP.
           05  BIG-NUM PICTURE 9(18) VALUE 123456789012345678.
       01  DEC-GROUP.
           05  DEC-NUM PICTURE 9(16)V99 VALUE 1234567890123456.78.
       01  ONE-GROUP.
           05  ONE-DIG PICTURE 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY BIG-GROUP.
           DISPLAY DEC-GROUP.
           DISPLAY ONE-GROUP.
           EXIT PROGRAM.
       END PROGRAM NUMPIC.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-4
      *> rules: [1985-GR-VI.5.9.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.4 GR4 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMPIC.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ITEM    PIC A9XX.
       01  W-OTHER   PIC 9X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1A2B" TO W-ITEM.
           DISPLAY W-ITEM.
           MOVE "Z*" TO W-OTHER.
           DISPLAY W-OTHER.
           EXIT PROGRAM.
       END PROGRAM ALNUMPIC.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-5
      *> rules: [1985-GR-VI.5.9.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.4 GR5 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. AEDIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  W-ED1 PIC XXBXX.
000600 01  W-ED2 PIC X/X0X.
000700 PROCEDURE DIVISION.
000800 P1.
000900     MOVE "ABCD" TO W-ED1.
001000     MOVE "XYZ" TO W-ED2.
001100     DISPLAY W-ED1.
001200     DISPLAY W-ED2.
001300     EXIT PROGRAM.
       END PROGRAM AEDIT.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-6
      *> rules: [1985-GR-VI.5.9.4-6]
      *> portable: unverified
      *>---
      *> §1985:VI.5.9.4 GR6 (THE PICTURE CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0802 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNE.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NE-ITEM PIC Z(18)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO NE-ITEM.
           DISPLAY NE-ITEM.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-7
      *> rules: [1985-GR-VI.5.9.4-7]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.4 GR7 (THE PICTURE CLAUSE): "An unsigned nonzero
      *> integer which is enclosed in parentheses following the symbols
      *> 'A', ',', 'X', '9', 'P', 'Z', '*', 'B', '/', '0', '+', '-', or
      *> the currency symbol indicates the number of consecutive
      *> occurrences of the symbol" (cite.py: OK; kb/Work PB5118). Each
      *> item repeats a listed symbol, and each edits as its expansion:
      *> $$$9 12 -> " $12"; +++9 -5 -> "  -5"; 99BB9 123 -> "12  3";
      *> ZZ9 7 -> "  7"; **9 7 -> "**7"; 99/9 123 -> "12/3";
      *> 9900 12 -> "1200"; 99,999 12345 -> "12,345"; XXX "ABC".
      *> The refusals of V(1), S(1) and CR(1) are
      *> 13.18.40-PICTURE/pb5118-repeat-after-{v,s,cr}-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICREP7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC $(3)9.
       01  E2 PIC +(3)9.
       01  E3 PIC 9(2)B(2)9.
       01  E4 PIC Z(2)9.
       01  E5 PIC *(2)9.
       01  E6 PIC 9(2)/(1)9.
       01  E7 PIC 9(2)0(2).
       01  E8 PIC 9(2),(1)9(3).
       01  E9 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO E1.
           MOVE -5 TO E2.
           MOVE 123 TO E3.
           MOVE 7 TO E4.
           MOVE 7 TO E5.
           MOVE 123 TO E6.
           MOVE 12 TO E7.
           MOVE 12345 TO E8.
           MOVE "ABC" TO E9.
           DISPLAY "[" E1 "]".
           DISPLAY "[" E2 "]".
           DISPLAY "[" E3 "]".
           DISPLAY "[" E4 "]".
           DISPLAY "[" E5 "]".
           DISPLAY "[" E6 "]".
           DISPLAY "[" E7 "]".
           DISPLAY "[" E8 "]".
           DISPLAY "[" E9 "]".
           EXIT PROGRAM.
       END PROGRAM PICREP7.
      *>--- test
      *> id: 1985-GR-VI_5_9_4-8
      *> rules: [1985-GR-VI.5.9.4-8]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.4 GR8 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-A.
           05  WS-A PIC 9PP.
       01  GRP-B.
           05  WS-B PIC 999.
       01  GRP-C.
           05  WS-C PIC PP9.
       01  GRP-D.
           05  WS-D PIC V999.
       PROCEDURE DIVISION.
       P1.
           MOVE 500 TO WS-A.
           DISPLAY GRP-A.
           MOVE WS-A TO WS-B.
           DISPLAY GRP-B.
           MOVE .005 TO WS-C.
           DISPLAY GRP-C.
           MOVE WS-C TO WS-D.
           DISPLAY GRP-D.
           IF WS-A = 500 DISPLAY "EQUAL".
           EXIT PROGRAM.
       END PROGRAM PTEST.
      *>--- test
      *> id: 1985-GR-VI_5_9_5-2
      *> rules: [1985-GR-VI.5.9.5-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR2 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EDTEST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  W-SRC  PIC X(6) VALUE "ABCDEF".
000700 01  W-ED   PIC XX/XXBXX0.
000800 PROCEDURE DIVISION.
000900 P1.
001000     MOVE W-SRC TO W-ED.
001100     DISPLAY W-ED.
001200     EXIT PROGRAM.
       END PROGRAM EDTEST.
