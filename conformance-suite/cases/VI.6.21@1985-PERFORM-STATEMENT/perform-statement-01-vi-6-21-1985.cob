      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_21_2
      *> rules: [1985-FMT-VI.6.21.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.2 (THE PERFORM STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  CNT PIC 9 VALUE 0.
       77  N   PIC 9 VALUE 2.
       77  I   PIC 9 VALUE 0.
       77  J   PIC 9 VALUE 0.
       01  CNT-E PIC X.
       01  I-E PIC X.
       01  J-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PA.
           PERFORM PA THRU PB.
           PERFORM PB THROUGH PC.
           PERFORM DISPLAY "INLINE" END-PERFORM.
           PERFORM 3 TIMES
               ADD 1 TO CNT
               MOVE CNT TO CNT-E
               DISPLAY "PASS " CNT-E
           END-PERFORM.
           PERFORM PC N TIMES.
           MOVE 0 TO CNT.
           PERFORM PD UNTIL CNT = 2.
           PERFORM PD WITH TEST AFTER UNTIL CNT > 1.
           PERFORM WITH TEST BEFORE UNTIL CNT > 1
               DISPLAY "NEVER"
           END-PERFORM.
           PERFORM PE VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM 3 BY -1 UNTIL J < 2.
           PERFORM WITH TEST AFTER VARYING I FROM 5 BY -2 UNTIL I = 1
               MOVE I TO I-E
               DISPLAY "V" I-E
           END-PERFORM.
           EXIT PROGRAM.
       PA.
           DISPLAY "A".
       PB.
           DISPLAY "B".
       PC.
           DISPLAY "C".
       PD.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "D" CNT-E.
       PE.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "E" I-E J-E.
       END PROGRAM PERFT.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-1
      *> rules: [1985-GR-VI.6.21.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR1 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFBY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  I       PIC 9 VALUE 0.
       77  J       PIC 9 VALUE 0.
       77  STEP-I  PIC 9 VALUE 1.
       77  STEP-J  PIC 9 VALUE 1.
       01  I-E PIC X.
       01  J-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SHOW-PARA
               VARYING I FROM 1 BY STEP-I UNTIL I > 2
               AFTER J FROM 1 BY STEP-J UNTIL J > 2.
           EXIT PROGRAM.
       SHOW-PARA.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "I=" I-E " J=" J-E.
       END PROGRAM PERFBY.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-10
      *> rules: [1985-GR-VI.6.21.4-10]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR10 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the confirmation pass (the redraft of a
      *> WEAK or WRONG record, whose filed defect was fixed; re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERF10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N    PIC S9 VALUE 3.
       01  C    PIC 99 VALUE 0.
       01  I    PIC 9  VALUE 0.
       01  J    PIC 9  VALUE 0.
       01  C-E PIC Z9.
       01  I-E PIC X.
       01  J-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM BUMP-PARA.
           MOVE C TO C-E
           DISPLAY "A " C-E.
           MOVE 0 TO C.
           PERFORM BUMP-N-PARA N TIMES.
           MOVE C TO C-E
           DISPLAY "B " C-E.
           MOVE 0 TO C.
           MOVE 0 TO N.
           PERFORM BUMP-PARA N TIMES.
           MOVE -2 TO N.
           PERFORM BUMP-PARA N TIMES.
           MOVE C TO C-E
           DISPLAY "B0 " C-E.
           PERFORM BUMP-PARA 2 TIMES.
           MOVE C TO C-E
           DISPLAY "B2 " C-E.
           PERFORM BUMP-PARA UNTIL C > 4.
           MOVE C TO C-E
           DISPLAY "C1 " C-E.
           PERFORM BUMP-PARA UNTIL C > 4.
           MOVE C TO C-E
           DISPLAY "C2 " C-E.
           PERFORM BUMP-PARA WITH TEST AFTER UNTIL C > 4.
           MOVE C TO C-E
           DISPLAY "C3 " C-E.
           PERFORM SHOW-I VARYING I FROM 1 BY 2 UNTIL I > 5.
           MOVE I TO I-E
           DISPLAY "D1 END " I-E.
           PERFORM SHOW-I VARYING I FROM 4 BY 1 UNTIL I > 3.
           MOVE I TO I-E
           DISPLAY "D2 END " I-E.
           PERFORM SHOW-I WITH TEST AFTER
               VARYING I FROM 4 BY 1 UNTIL I > 3.
           MOVE I TO I-E
           DISPLAY "D3 END " I-E.
           PERFORM SKIP-I VARYING I FROM 1 BY 1 UNTIL I > 5.
           MOVE I TO I-E
           DISPLAY "D4 END " I-E.
           PERFORM SHOW-IJ
               VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM I BY 1 UNTIL J > 2.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "D5 END " I-E " " J-E.
           PERFORM SHOW-IJ WITH TEST AFTER
               VARYING I FROM 1 BY 1 UNTIL I = 2
               AFTER J FROM 1 BY 1 UNTIL J = 2.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "D6 END " I-E " " J-E.
           EXIT PROGRAM.
       BUMP-PARA.
           ADD 1 TO C.
       BUMP-N-PARA.
           ADD 1 TO C.
           MOVE 5 TO N.
       SHOW-I.
           MOVE I TO I-E
           DISPLAY "I=" I-E.
       SKIP-I.
           MOVE I TO I-E
           DISPLAY "S=" I-E.
           IF I = 2 MOVE 4 TO I.
       SHOW-IJ.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "I=" I-E " J=" J-E.
       END PROGRAM PERF10.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-11
      *> rules: [1985-GR-VI.6.21.4-11]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR11 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFRNG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PARA-A THRU PARA-C.
           DISPLAY "BACK".
           EXIT PROGRAM.
       PARA-A.
           DISPLAY "A".
           GO TO PARA-X.
       PARA-B.
           DISPLAY "B".
       PARA-C.
           DISPLAY "C".
       PARA-X.
           DISPLAY "X".
           GO TO PARA-C.
       END PROGRAM PERFRNG.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-14
      *> rules: [1985-GR-VI.6.21.4-14]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR14 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PARA-A THRU PARA-M.
           EXIT PROGRAM.
       PARA-A.
           DISPLAY "A".
       PARA-D.
           PERFORM PARA-F THRU PARA-J.
       PARA-F.
           DISPLAY "F".
       PARA-J.
           DISPLAY "J".
       PARA-M.
           DISPLAY "M".
       END PROGRAM PERFTST.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-15
      *> rules: [1985-GR-VI.6.21.4-15]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR15 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR15.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       P0.
           PERFORM IND-SECT.
           PERFORM FIX-SECT.
           EXIT PROGRAM.
       FIX-SECT SECTION 10.
       P1.
           DISPLAY "FIXED".
       IND-SECT SECTION 60.
       P2.
           DISPLAY "INDEPENDENT".
       END PROGRAM GR15.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-16
      *> rules: [1985-GR-VI.6.21.4-16]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR16 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPRF.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M1.
           GO TO I1.
       FIX-SEC SECTION 10.
       F1.
           DISPLAY "FIXED".
       IND-SEC SECTION 50.
       I1.
           PERFORM FIX-SEC.
           PERFORM I2.
           EXIT PROGRAM.
       I2.
           DISPLAY "INDEP".
       END PROGRAM SEGPRF.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-2
      *> rules: [1985-GR-VI.6.21.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR2 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFIX.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
       01  START-VAL PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO TBL.
           PERFORM SHOW-PARA VARYING IX FROM START-VAL BY 1
               UNTIL IX > 3.
           EXIT PROGRAM.
       SHOW-PARA.
           DISPLAY ELT (IX).
       END PROGRAM PERFIX.
      *>--- test
      *> id: 1985-GR-VI_6_21_4-5
      *> rules: [1985-GR-VI.6.21.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR5 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INLINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  I PIC 9 VALUE 0.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       P1.
           PERFORM 2 TIMES
               ADD 1 TO I
               MOVE I TO I-E
               DISPLAY "IN " I-E
           END-PERFORM
           MOVE I TO I-E
           DISPLAY "OUT " I-E
           EXIT PROGRAM.
       END PROGRAM INLINE.
      *>--- test
      *> id: w85_pb440_perform_range_composition
      *> rules: [1985-GR-VI.6.21.4-8]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb440_perform_range_composition, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.6.21.4 GR8 "There is no necessary relationship
      *>     between procedure-name-1 and procedure-name-2 except
      *>     that a consecutive sequence"
      *> kb/Work PB440 - how an out-of-line PERFORM's SPECIFIED SET OF STATEMENTS is composed (ISO 14.9.28.4
      *> GR4/GR5/GR6). Every shape below was previously pinned ONLY by AssertSameAsLegacy differentials in
      *> SectionDifferentialTests, which measure the legacy oracle and can close no row; this program measures
      *> the rule.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> EMPTYPARA - EMPTY-PARA is a paragraph with NO sentences. It still has its own place in the procedure
      *>   sequence, so GR4's set is "all statements beginning with the first statement of procedure-name-1 and
      *>   ending with the last statement of procedure-name-1" over a paragraph that has none: nothing runs, and
      *>   GR5 a)'s return mechanism ("after the last statement of procedure-name-1") fires immediately, so the
      *>   FOLLOWING paragraph PA does NOT run. Three times over nothing is still nothing => N=   0.
      *>   (This is the case that must stay correct after PB440 made the empty SECTION a first-class range.)
      *> PARATHRU  - GR4: PERFORM PA THRU PC is "all statements beginning with the first statement of PA and
      *>   ending with the last statement of PC" => 1 + 2 + 4, and GR5 b) puts the return after PC's last
      *>   statement, so PD does not run => N=   7.
      *> SECTION   - procedure-name-2 omitted and procedure-name-1 a SECTION: the set runs from the first
      *>   statement of its first paragraph through the last statement of its last (GR4 + 14.4.3), and GR5 a)
      *>   returns there, so NEXT-SEC does not run => 10 + 20 = N=  30.
      *> SAMETHRU  - PERFORM WORK-SEC THRU WORK-SEC names the same section twice; GR4's set is unchanged and
      *>   GR5 b)'s return is after the same last statement => N=  30.
      *> INVERTED  - GR6: "There is no necessary relationship between procedure-name-1 and procedure-name-2
      *>   except that a consecutive sequence of operations is to be executed beginning at the procedure named
      *>   procedure-name-1 and ending with the execution of the procedure named procedure-name-2." INV-A
      *>   physically PRECEDES INV-B and is reached by the GO TO written in INV-B, so the sequence is INV-B then
      *>   INV-A => 200 + 100 = N= 300. (NIST NC102A PFM-TEST-F1-10 is the same shape.)
      *> SPAN      - procedure-name-1 is the EMPTY section EMPTY-SEC (14.4.2). It has no first statement, so the
      *>   consecutive sequence GR6 describes begins at what follows it, and GR5 b) puts the return after
      *>   TAIL-SEC's last statement => TAIL-P runs once => N=1000. The composition needs no special case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440RANGECOMP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           MOVE 0 TO N
           PERFORM EMPTY-PARA 3 TIMES
           MOVE N TO N-E
           DISPLAY "EMPTYPARA N=" N-E
           MOVE 0 TO N
           PERFORM PA THRU PC
           MOVE N TO N-E
           DISPLAY "PARATHRU N=" N-E
           MOVE 0 TO N
           PERFORM WORK-SEC
           MOVE N TO N-E
           DISPLAY "SECTION N=" N-E
           MOVE 0 TO N
           PERFORM WORK-SEC THRU WORK-SEC
           MOVE N TO N-E
           DISPLAY "SAMETHRU N=" N-E
           MOVE 0 TO N
           PERFORM INV-B THRU INV-A
           MOVE N TO N-E
           DISPLAY "INVERTED N=" N-E
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU TAIL-SEC
           MOVE N TO N-E
           DISPLAY "SPAN N=" N-E
           EXIT PROGRAM.
       EMPTY-PARA.
       PA.
           ADD 1 TO N.
       PB.
           ADD 2 TO N.
       PC.
           ADD 4 TO N.
       PD.
           ADD 8 TO N.
       WORK-SEC SECTION.
       WORK-A.
           ADD 10 TO N.
       WORK-B.
           ADD 20 TO N.
       NEXT-SEC SECTION.
       NEXT-A.
           ADD 40 TO N.
       INV-SEC SECTION.
       INV-A.
           ADD 100 TO N.
       INV-B.
           ADD 200 TO N
           GO TO INV-A.
       EMPTY-SEC SECTION.
       TAIL-SEC SECTION.
       TAIL-P.
           ADD 1000 TO N.
       END PROGRAM PB440RANGECOMP85.
      *>--- test
      *> id: g85_bf17_03
      *> rules: [1985-GR-VI.6.21.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.4 GR9 - a set of statements reached other
      *> than by PERFORM passes through its last statement to the
      *> next executable statement.
      * P-A is the set of PERFORM P-A, and P-A THRU P-B the set of
      * a second PERFORM; both PERFORMs have completed when GO TO
      * enters P-A. GR9: control then passes through the end of
      * P-A into P-B, and through the end of P-B into P-C, as if no
      * PERFORM referenced either set. A return point left armed
      * at the end of P-A or P-B would print M1 or M2 again (or
      * lose C) instead of the lines A3, B, C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1703.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM P-A.
           DISPLAY "M1".
           PERFORM P-A THRU P-B.
           DISPLAY "M2".
           GO TO P-A.
       P-A.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "A" N-E.
       P-B.
           DISPLAY "B".
       P-C.
           DISPLAY "C".
           EXIT PROGRAM.
       END PROGRAM G85BF1703.
      *>--- test
      *> id: g85_bf17_01
      *> rules: [1985-SR-VI.6.21.3-10]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.3 SR10 - condition-1 and condition-2 of a
      *> PERFORM may be any conditional expression (VI-54).
      * SR10 OPENS the UNTIL slot to every 1985 conditional
      * expression, so each leg puts a different form of section
      * VI.6.3 there and prints a count derived from that form's
      * own rules. A slot narrowed to simple relations fails to
      * translate; a slot that evaluates a form wrongly prints a
      * different digit. The last leg is condition-2 of format 4;
      * it is out-of-line because SR2 forbids AFTER in-line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1701.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A       PIC 9     VALUE 0.
       01 B       PIC 9     VALUE 0.
       01 A2      PIC 9     VALUE 0.
       01 A3      PIC 9     VALUE 0.
       01 ST      PIC 9     VALUE 0.
          88 ST-DONE        VALUE 1.
       01 C-CN    PIC 9     VALUE 0.
       01 SNEG    PIC S9(3) VALUE -3.
       01 SPOS    PIC S9(3) VALUE -3.
       01 C-SGN1  PIC 9     VALUE 0.
       01 C-SGN2  PIC 9     VALUE 0.
       01 CX      PIC X(3)  VALUE "123".
       01 C-CLS   PIC 9     VALUE 0.
       01 EA      PIC 9     VALUE 0.
       01 EB      PIC 9     VALUE 5.
       01 NA      PIC 9     VALUE 0.
       01 VI      PIC 9     VALUE 0.
       01 VJ      PIC 9     VALUE 0.
       01 C-AF    PIC 9     VALUE 0.
       01  A-E PIC X.
       01  A2-E PIC X.
       01  A3-E PIC X.
       01  C-CN-E PIC X.
       01  C-SGN1-E PIC X.
       01  C-SGN2-E PIC X.
       01  C-CLS-E PIC X.
       01  EA-E PIC X.
       01  NA-E PIC X.
       01  C-AF-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      * (a) complex condition (VI.6.3.2) with parentheses: B is 0,
      * so the condition first holds when A reaches 3.
           PERFORM UNTIL (A > 2 AND B = 0) OR A > 5
               ADD 1 TO A
           END-PERFORM.
           MOVE A TO A-E
           DISPLAY "SR10-COMPLEX=" A-E.
      * (b) abbreviated combined relation (VI.6.3.3): A2 = 3 OR 2
      * OR 1 is (A2 = 3) OR (A2 = 2) OR (A2 = 1); true at 1 only
      * through the inserted subject and operator (a dropped
      * abbreviation runs to 3).
           PERFORM UNTIL A2 = 3 OR 2 OR 1
               ADD 1 TO A2
           END-PERFORM.
           MOVE A2 TO A2-E
           DISPLAY "SR10-ABBREV=" A2-E.
      * (c) VI.6.3.3 table: a > b AND NOT < c expands to
      * (a > b) AND (a NOT < c); so (A3 NOT < 2) AND (A3 NOT > 9)
      * is false at 0 and 1 and first true at 2.
           PERFORM UNTIL A3 NOT < 2 AND NOT > 9
               ADD 1 TO A3
           END-PERFORM.
           MOVE A3 TO A3-E
           DISPLAY "SR10-ABBNOT=" A3-E.
      * (d) condition-name condition: true once ST holds 1.
           PERFORM UNTIL ST-DONE
               ADD 1 TO C-CN
               ADD 1 TO ST
           END-PERFORM.
           MOVE C-CN TO C-CN-E
           DISPLAY "SR10-CONDNM=" C-CN-E.
      * (e) sign condition true at entry: TEST BEFORE is implied
      * (SR3), so GR10c passes control to the end: zero passes.
           PERFORM UNTIL SNEG IS NEGATIVE
               ADD 1 TO C-SGN1
           END-PERFORM.
           MOVE C-SGN1 TO C-SGN1-E
           DISPLAY "SR10-SIGN-T=" C-SGN1-E.
      * (f) NOT NEGATIVE: -3, -2, -1 are negative, 0 is not; three
      * passes.
           PERFORM UNTIL SPOS IS NOT NEGATIVE
               ADD 1 TO C-SGN2
               ADD 1 TO SPOS
           END-PERFORM.
           MOVE C-SGN2 TO C-SGN2-E
           DISPLAY "SR10-SIGN-F=" C-SGN2-E.
      * (g) negated class condition: "123" is NUMERIC, "12A" is
      * not, so exactly one pass.
           PERFORM UNTIL NOT (CX IS NUMERIC)
               ADD 1 TO C-CLS
               MOVE "12A" TO CX
           END-PERFORM.
           MOVE C-CLS TO C-CLS-E
           DISPLAY "SR10-CLASS =" C-CLS-E.
      * (h) relation of two arithmetic expressions: EA + 1 > 4 is
      * first true at EA = 4.
           PERFORM UNTIL EA + 1 > EB - 1
               ADD 1 TO EA
           END-PERFORM.
           MOVE EA TO EA-E
           DISPLAY "SR10-ARITH =" EA-E.
      * (i) nested parentheses: first true at NA = 2.
           PERFORM UNTIL ((NA > 1) AND ((NA = 2) OR (NA = 4)))
               ADD 1 TO NA
           END-PERFORM.
           MOVE NA TO NA-E
           DISPLAY "SR10-NESTED=" NA-E.
      * (j) condition-2: VJ = 3 OR 2 admits VJ = 1 only, true at 2
      * through the abbreviated disjunct (a dropped abbreviation
      * gives 4); VI admits 1 and 2 (GR10d), so the set is executed
      * twice.
           PERFORM COUNT-P VARYING VI FROM 1 BY 1 UNTIL VI > 2
               AFTER VJ FROM 1 BY 1 UNTIL VJ = 3 OR 2.
           MOVE C-AF TO C-AF-E
           DISPLAY "SR10-COND-2=" C-AF-E.
           EXIT PROGRAM.
       COUNT-P.
           ADD 1 TO C-AF.
       END PROGRAM G85BF1701.
