      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_23_4-3
      *> rules: [1985-GR-VI.6.23.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.4 GR3 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX1.
       01  TBL2.
           05  ELT2 PIC XX OCCURS 5 TIMES INDEXED BY IX2.
       01  NTBL.
           05  NEL PIC 9 OCCURS 5 TIMES.
       01  XD USAGE IS INDEX.
       01  N1 PIC 9 VALUE 1.
       01  N2 PIC 99 VALUE 2.
       01  N1-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDE" TO TBL.
           MOVE "AABBCCDDEE" TO TBL2.
           MOVE "00000" TO NTBL.
           SET IX1 TO 4.
           DISPLAY ELT (IX1).
           SET IX2 TO IX1.
           DISPLAY ELT2 (IX2).
           SET IX1 TO N2.
           DISPLAY ELT (IX1).
           SET XD TO IX2.
           SET IX2 TO 1.
           DISPLAY ELT2 (IX2).
           SET IX2 TO XD.
           DISPLAY ELT2 (IX2).
           SET IX1 TO 3.
           SET N1 NEL (N1) TO IX1.
           MOVE N1 TO N1-E
           DISPLAY N1-E.
           DISPLAY NTBL.
           EXIT PROGRAM.
       END PROGRAM SETTST.
      *>--- test
      *> id: pb5978-set-index-data-item-cites-gr3b-85
      *> rules: [1985-GR-VI.6.23.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5978. A refusal at 85. §1985:VI.6.23.4 GR3b (cite.py:
      *> OK): "If identifier-1 references an index data item, it may be
      *> set equal to either the content of index-name-2 or
      *> identifier-2 where identifier-2 also references an index data
      *> item". XD is an index data item and 3 is an integer literal,
      *> the "No/3b" cell of GR5's table. The refusal cites GR3b, the
      *> rule the statement breaks, never §1985:VI.6.23.3 SR2. A
      *> compiler that accepts the SET, or one that names SR2, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5978S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XD USAGE IS INDEX.
       PROCEDURE DIVISION.
       P-1.
           SET XD TO 3
           STOP RUN.
      *>--- test
      *> id: pb5978-set-integer-item-cites-gr3c-85
      *> rules: [1985-GR-VI.6.23.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5978. A refusal at 85. §1985:VI.6.23.4 GR3c (cite.py:
      *> OK): "If identifier-1 does not reference an index data item,
      *> it may be set only to an occurrence number that corresponds
      *> to the value of index-name-2. Neither identifier-2 nor
      *> integer-1 can be used in this case." K is an elementary
      *> integer item, so it satisfies §1985:VI.6.23.3 SR2 and is a
      *> legal identifier-1; the statement is refused for GR3c (the
      *> "No/3c" cell of GR5's table: integer data item receiving an
      *> integer literal). The refusal cites GR3c, not SR2, which the
      *> program satisfies. A compiler that accepts the SET, or one
      *> that names SR2, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5978S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       P-1.
           SET K TO 3
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_23_4-4
      *> rules: [1985-GR-VI.6.23.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.4 GR4 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUPBY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STEP-VALUES   PIC X(5) VALUE "21111".
       01  STEP-TABLE REDEFINES STEP-VALUES.
           05  ST        PIC 9 OCCURS 5 TIMES INDEXED BY IX1 IX2.
       01  OUT-LINE.
           05  N1        PIC 9.
           05  FILLER    PIC X VALUE SPACE.
           05  N2        PIC 9.
       PROCEDURE DIVISION.
       P1.
           SET IX1 TO 1.
           SET IX2 TO 1.
           SET IX1 IX2 UP BY ST (IX1).
           SET N1 TO IX1.
           SET N2 TO IX2.
           DISPLAY OUT-LINE.
           EXIT PROGRAM.
       END PROGRAM SETUPBY.
      *>--- test
      *> id: 1985-GR-VI_6_23_4-5
      *> rules: [1985-GR-VI.6.23.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.4 GR5 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX1 IX2.
       01  XD1 USAGE IS INDEX.
       01  XD2 USAGE IS INDEX.
       01  N PIC 9 VALUE 4.
       01  M PIC 9 VALUE 0.
       01  M-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDE" TO TBL.
           SET IX1 TO 2.
           DISPLAY ELT (IX1).
           SET IX1 TO N.
           DISPLAY ELT (IX1).
           SET M TO IX1.
           MOVE M TO M-E
           DISPLAY M-E.
           SET IX1 TO 5.
           SET IX2 TO IX1.
           DISPLAY ELT (IX2).
           SET XD1 TO IX2.
           SET XD2 TO XD1.
           SET IX1 TO 1.
           SET IX1 TO XD2.
           DISPLAY ELT (IX1).
           SET IX2 TO 3.
           SET IX2 TO XD1.
           DISPLAY ELT (IX2).
           EXIT PROGRAM.
       END PROGRAM SETTBL.
      *>--- test
      *> id: 1985-GR-VI_6_23_4-7
      *> rules: [1985-GR-VI.6.23.4-7]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.4 GR7 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTRUE.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC 9 VALUE 0.
           88  CODE-OK VALUE 5 3 7.
       01  WS-CODE-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CODE-OK TO TRUE.
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY "CODE=" WS-CODE-E.
           EXIT PROGRAM.
       END PROGRAM SETTRUE.
      *>--- test
      *> id: g85_bf17_04
      *> rules: [1985-GR-VI.6.23.4-8]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.4 GR8 - several condition-names in one
      *> format 4 SET act as separate SETs in the written order.
      * GR7 places each condition-name's first VALUE literal in
      * its conditional variable. H-ONE and H-TWO share WS-H, so
      * the order is visible: the later one wins.
      *   SET H-ONE H-TWO -> 1 then 2: H12=2
      *   SET H-TWO H-ONE -> 2 then 1: H21=1
      *   SET F-YES H-TWO -> two variables, both set: F=Y H=2
      * H-TWO's VALUE 2 5 places 2, its first literal (GR7).
      * A SET that ignored order, or set only the first name,
      * prints a different digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1704.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-H PIC 9 VALUE 0.
          88 H-ONE VALUE 1.
          88 H-TWO VALUE 2 5.
       01 WS-F PIC X VALUE "N".
          88 F-YES VALUE "Y".
       01  WS-H-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET H-ONE H-TWO TO TRUE.
           MOVE WS-H TO WS-H-E
           DISPLAY "H12=" WS-H-E.
           SET H-TWO H-ONE TO TRUE.
           MOVE WS-H TO WS-H-E
           DISPLAY "H21=" WS-H-E.
           SET F-YES H-TWO TO TRUE.
           MOVE WS-H TO WS-H-E
           DISPLAY "F=" WS-F " H=" WS-H-E.
           EXIT PROGRAM.
       END PROGRAM G85BF1704.
      *>--- test
      *> id: 1985-SR-VI_6_23_3-1
      *> rules: [1985-SR-VI.6.23.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.3 SR1 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETREC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  TBL.
000600     05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX-1 IX-2.
000700 01  N1 PIC 9 VALUE 0.
000800 01  N2 PIC 9 VALUE 0.
       01  N1-E PIC X.
       01  N2-E PIC X.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     SET IX-1 IX-2 TO 3.
001200     SET IX-1 IX-2 UP BY 1.
001300     SET N1 N2 TO IX-2.
           MOVE N1 TO N1-E
           MOVE N2 TO N2-E
001400     DISPLAY N1-E " " N2-E.
001500     SET N1 TO IX-1.
           MOVE N1 TO N1-E
001600     DISPLAY N1-E.
001700     EXIT PROGRAM.
       END PROGRAM SETREC.
      *>--- test
      *> id: 1985-SR-VI_6_23_3-2
      *> rules: [1985-SR-VI.6.23.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.23.3 SR2 (THE SET STATEMENT). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the confirmation pass (the
      *> redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 NUM PIC 99 VALUE 3.
       01 FRC PIC 9V9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           SET IX TO FRC.
           SET NUM TO IX.
           DISPLAY NUM.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_23_3-3
      *> rules: [1985-SR-VI.6.23.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.23.3 SR3 (THE SET STATEMENT). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N PIC 9V9 VALUE 1.0.
       01  M PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 1.
           SET IX UP BY N.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_23_3-4
      *> rules: [1985-SR-VI.6.23.3-4]
      *> portable: unverified
      *>---
      *> §1985:VI.6.23.3 SR4 (THE SET STATEMENT). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           SET IX TO -1.
           STOP RUN.
