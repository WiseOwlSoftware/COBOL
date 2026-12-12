      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_23_2
      *> rules: [1985-FMT-VI.6.23.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.2 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 10 TIMES INDEXED BY IX IY.
       01  N PIC 99.
       01  M PIC 99 VALUE 2.
       01  FLAG PIC 9 VALUE 0.
           88  FLAG-ON VALUE 1.
       01  COLOR PIC X VALUE SPACE.
           88  RED VALUE "R" "S".
       01  N-E PIC Z9.
       01  FLAG-E PIC X.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           SET IX UP BY 2.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           SET IX DOWN BY 1.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           SET IY IX TO M.
           SET IX IY UP BY M.
           SET IY TO IX.
           SET IX DOWN BY 3.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           SET N TO IY.
           MOVE N TO N-E
           DISPLAY N-E.
           SET FLAG-ON RED TO TRUE.
           MOVE FLAG TO FLAG-E
           DISPLAY FLAG-E COLOR.
           SET SW1 TO ON.
           IF SW1-ON DISPLAY "ON" ELSE DISPLAY "NOT ON".
           SET SW1 TO OFF.
           IF SW1-OFF DISPLAY "OFF" ELSE DISPLAY "NOT OFF".
           EXIT PROGRAM.
       END PROGRAM SETTST.
      *>--- test
      *> id: pb4939-set-no-format-names-1985-clause-at-85
      *> rules: [1985-FMT-VI.6.23.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4939. At --std 85 the SET statement's governing clause is
      *> §1985:VI.6.23.2 (checked with cite.py --check), which prints Format 1
      *> (index assignment) and Format 2 (index arithmetic) as the formats
      *> that take receivers; Format 2 is SET {index-name-3} ... UP/DOWN BY
      *> and §1985:VI.6.23.4 GR4 describes it. WS-N is an integer data item,
      *> not an index-name, so no 1985 format admits it. The refusal names
      *> that clause and its formats, not the 2023 Format 14 and Format 10
      *> of §2023:14.9.39.2 that edition lacks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4939A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-N UP BY 1
           STOP RUN.
      *>--- test
      *> id: pb4939-set-not-admitted-cites-1985-rules-at-85
      *> rules: [1985-FMT-VI.6.23.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4939. At --std 85 a SET UP/DOWN BY list that holds an
      *> index-name beside an integer data item selects Format 2, whose
      *> receiving operand is index-name-3 (§1985:VI.6.23.2 Format 2,
      *> §1985:VI.6.23.4 GR4; both checked with cite.py --check). WS-N is
      *> an integer data item, so Format 2's own rule refuses it, and the
      *> refusal cites those 1985 clauses, not the 2023 ones.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4939B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 1.
       01 T.
          05 E OCCURS 5 INDEXED BY I1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-N I1 UP BY 2
           STOP RUN.
      *>--- test
      *> id: g85_bf11_03
      *> rules: [1985-GR-VI.6.23.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.4 GR1 - "Index-names are associated with a given
      *> table by being specified in the INDEXED BY phrase of the OCCURS
      *> clause for that table." Two tables of different element sizes
      *> (TS: 1 character, TL: 3 characters) each name their own index.
      *> SET IS1 IL1 TO 2 sets both to occurrence 2 (GR3a); each
      *> index then addresses occurrence 2 OF ITS OWN TABLE: TS (IS1) =
      *> "b", TL (IL1) = "BBB". SET IL1 TO IS1 carries the occurrence
      *> number from one table's index to the other's (GR3a), so after
      *> SET IS1 TO 4 both address occurrence 4: "d" and "DDD". After
      *> SET IS1 UP BY 1 from 2 (GR4), TS (IS1) = "c" while TL (IL1),
      *> set to 2, is still "BBB". An index associated with the wrong
      *> table, or holding a displacement of the wrong element size,
      *> prints another element.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. G85BF1103.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  TSV       PIC X(4) VALUE "abcd".
000600 01  TSR REDEFINES TSV.
000700     05  TS    PIC X OCCURS 4 TIMES INDEXED BY IS1.
000800 01  TLV       PIC X(12) VALUE "AAABBBCCCDDD".
000900 01  TLR REDEFINES TLV.
001000     05  TL    PIC X(3) OCCURS 4 TIMES INDEXED BY IL1.
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     SET IS1 IL1 TO 2.
001400     DISPLAY "S=" TS (IS1) " L=" TL (IL1).
001500     SET IS1 TO 4.
001600     SET IL1 TO IS1.
001700     DISPLAY "S=" TS (IS1) " L=" TL (IL1).
001800     SET IS1 TO 2.
001900     SET IS1 UP BY 1.
002000     SET IL1 TO 2.
002100     DISPLAY "S=" TS (IS1) " L=" TL (IL1).
002200     EXIT PROGRAM.
       END PROGRAM G85BF1103.
      *>--- test
      *> id: 1985-GR-VI_6_23_4-2
      *> rules: [1985-GR-VI.6.23.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.23.4 GR2 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIDX.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-DATA PIC X(5) VALUE "ABCDE".
       01  T-TAB REDEFINES T-DATA.
           05  T-EL PIC X OCCURS 5 TIMES INDEXED BY IX1 IX2.
       PROCEDURE DIVISION.
       P-MAIN.
           SET IX1 TO 3.
           DISPLAY T-EL (IX1).
           SET IX2 TO IX1.
           DISPLAY T-EL (IX2).
           SET IX2 UP BY 2.
           DISPLAY T-EL (IX2).
           SET IX2 DOWN BY 4.
           DISPLAY T-EL (IX2).
           EXIT PROGRAM.
       END PROGRAM SETIDX.
