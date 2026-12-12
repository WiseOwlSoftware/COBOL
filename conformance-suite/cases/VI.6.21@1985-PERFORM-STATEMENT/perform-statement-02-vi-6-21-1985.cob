      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf17_02
      *> rules: [1985-SR-VI.6.21.3-12]
      *> accept: [85]
      *>---
      *> §1985:VI.6.21.3 SR12 - at least six AFTER phrases are
      *> permitted in format 4; this PERFORM writes six.
      * A parse-only witness would pass a sixth AFTER that nests
      * or resets wrongly, so the program pins the sequence
      * §1985:VI.6.21.4 GR10d gives: each AFTER item goes through
      * a complete cycle each time the item of the preceding
      * phrase is augmented. Seven items, each 1 BY 1 UNTIL > 2:
      *   COUNT 128 = 2 ** 7 executions of the set.
      *   SNAP2 1111112: the last AFTER item varies fastest, so
      *   the second execution sees only I7 augmented.
      *   FINAL 3111111: at termination each AFTER item holds its
      *   FROM value and the VARYING item exceeds its last used
      *   setting by one increment (GR10d).
      * Out-of-line, because SR2 forbids AFTER in an in-line
      * format 4 PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1702.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I1  PIC 9 VALUE 0.
       01 I2  PIC 9 VALUE 0.
       01 I3  PIC 9 VALUE 0.
       01 I4  PIC 9 VALUE 0.
       01 I5  PIC 9 VALUE 0.
       01 I6  PIC 9 VALUE 0.
       01 I7  PIC 9 VALUE 0.
       01 CNT PIC 9(3) VALUE 0.
       01 SNAP2.
          05 P1 PIC 9 VALUE 0.
          05 P2 PIC 9 VALUE 0.
          05 P3 PIC 9 VALUE 0.
          05 P4 PIC 9 VALUE 0.
          05 P5 PIC 9 VALUE 0.
          05 P6 PIC 9 VALUE 0.
          05 P7 PIC 9 VALUE 0.
       01 FINALT.
          05 Q1 PIC 9 VALUE 0.
          05 Q2 PIC 9 VALUE 0.
          05 Q3 PIC 9 VALUE 0.
          05 Q4 PIC 9 VALUE 0.
          05 Q5 PIC 9 VALUE 0.
          05 Q6 PIC 9 VALUE 0.
          05 Q7 PIC 9 VALUE 0.
       01  CNT-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM BODY-P
                   VARYING I1 FROM 1 BY 1 UNTIL I1 > 2
                   AFTER I2 FROM 1 BY 1 UNTIL I2 > 2
                   AFTER I3 FROM 1 BY 1 UNTIL I3 > 2
                   AFTER I4 FROM 1 BY 1 UNTIL I4 > 2
                   AFTER I5 FROM 1 BY 1 UNTIL I5 > 2
                   AFTER I6 FROM 1 BY 1 UNTIL I6 > 2
                   AFTER I7 FROM 1 BY 1 UNTIL I7 > 2.
           MOVE I1 TO Q1.
           MOVE I2 TO Q2.
           MOVE I3 TO Q3.
           MOVE I4 TO Q4.
           MOVE I5 TO Q5.
           MOVE I6 TO Q6.
           MOVE I7 TO Q7.
           MOVE CNT TO CNT-E
           DISPLAY "SR12-COUNT=" CNT-E.
           DISPLAY "SR12-SNAP2=" SNAP2.
           DISPLAY "SR12-FINAL=" FINALT.
           EXIT PROGRAM.
       BODY-P.
           ADD 1 TO CNT.
           IF CNT = 2
               MOVE I1 TO P1
               MOVE I2 TO P2
               MOVE I3 TO P3
               MOVE I4 TO P4
               MOVE I5 TO P5
               MOVE I6 TO P6
               MOVE I7 TO P7.
       END PROGRAM G85BF1702.
      *>--- test
      *> id: 1985-SR-VI_6_21_3-2
      *> rules: [1985-SR-VI.6.21.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.3 SR2 (THE PERFORM STATEMENT). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0900 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERF4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I PIC 9 VALUE 0.
       01  J PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM 1 BY 1 UNTIL J > 2
               DISPLAY I J
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: w85_1985-SR-VI_6_21_3-legal
      *> rules: [1985-SR-VI.6.21.3-2, 1985-SR-VI.6.21.3-4, 1985-SR-VI.6.21.3-9]
      *> accept: [85]
      *>---
      *> Rows 1985-SR-VI.6.21.3-2, -4 and -9 (THE PERFORM
      *>   STATEMENT): one program of the legal forms.
      *>   §1985:VI.6.21.3 SR2: "In format 4, if procedure-
      *>   name-1 is omitted, the AFTER phrase must not be
      *>   specified." (the in-line PERFORM VARYING has no
      *>   AFTER phrase; AFTER is written only with procedure-
      *>   name BUMP). §1985:VI.6.21.3 SR4: "Each identifier
      *>   represents a numeric elementary item described in
      *>   the Data Division. In format 2, identifier-1 must
      *>   be described as a numeric integer." (T, I and J are
      *>   numeric elementary items, and T in PERFORM T TIMES
      *>   is an integer). §1985:VI.6.21.3 SR9: "Literal in
      *>   the BY phrase must not be zero." (the BY literals
      *>   are 1 and 2).
      *> Derivation. INLINE: I runs 1 2 3 and S accumulates
      *>   1+2+3 = 6. NESTED: I takes 1 3 5 (the next 7
      *>   exceeds 5) and for each I, J takes 1 2, so BUMP
      *>   runs 3 x 2 = 6 times. TIMES: BUMP runs T = 3 times.
      *>   ZERO: the UNTIL condition I > 9 is false at I = 9
      *>   but the test is made before the first execution
      *>   (TEST BEFORE is the default), I = 9 is not greater
      *>   than 9, so the body runs once and I becomes 11: S =
      *>   1.
      *> How it can fail: a compiler that rejects a form or
      *>   runs the nested or timed loop a wrong number of
      *>   times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PERF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I      PIC 99 VALUE 0.
       01  J      PIC 9 VALUE 0.
       01  T      PIC 9 VALUE 3.
       01  S      PIC 99 VALUE 0.
       01  E-S    PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               ADD I TO S
           END-PERFORM.
           MOVE S TO E-S.
           DISPLAY "INLINE " E-S.
           MOVE 0 TO S.
           PERFORM BUMP VARYING I FROM 1 BY 2 UNTIL I > 5
                   AFTER J FROM 1 BY 1 UNTIL J > 2.
           MOVE S TO E-S.
           DISPLAY "NESTED " E-S.
           MOVE 0 TO S.
           PERFORM BUMP T TIMES.
           MOVE S TO E-S.
           DISPLAY "TIMES " E-S.
           MOVE 0 TO S.
           PERFORM VARYING I FROM 9 BY 2 UNTIL I > 9
               ADD 1 TO S
           END-PERFORM.
           MOVE S TO E-S.
           DISPLAY "ZERO " E-S.
           EXIT PROGRAM.
       BUMP.
           ADD 1 TO S.
       END PROGRAM W85PERF.
      *>--- test
      *> id: w85_l1_perform_test_before_default
      *> rules: [1985-SR-VI.6.21.3-3]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_perform_test_before_default, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.6.21.3 SR3 "║If neither the TEST BEFORE nor
      *>     the TEST AFTER phrase is specified, the TEST"
      *> ISO §2023:14.9.28.3 SR1 — "If neither the TEST BEFORE nor the TEST
      *> AFTER phrase is specified, the TEST BEFORE phrase is assumed."
      *>
      *> The rule is a DEFAULT, so it is observable only on a program
      *> shape that tells the two assumptions apart. Every loop below
      *> enters with its condition ALREADY TRUE and never changes it,
      *> which §2023:14.9.28.4 GR10 splits exactly:
      *>   "If the condition is true when the PERFORM statement is
      *>   entered, and the TEST BEFORE phrase is specified or implied,
      *>   no transfer to the specified set of statements takes place"
      *>       -> the body runs ZERO times;
      *>   "If the TEST AFTER phrase is specified, the PERFORM statement
      *>   functions as if the TEST BEFORE phrase were specified except
      *>   that the condition is tested after the specified set of
      *>   statements has been executed"
      *>       -> the body runs EXACTLY ONCE.
      *> So SR1 holds iff DEF equals BEFORE (0) and differs from
      *> AFTER (1). All three counts are PRINTED on every line, so the
      *> assertion cannot pass vacuously: a carrier whose loops never
      *> ran at all would print 0 0 0, and one whose loops always ran
      *> once would print 1 1 1. Neither is the derived answer.
      *>
      *> SR1 is a FORMATS 1 AND 2 rule, so all THREE carriers of the
      *> optional WITH TEST phrase are measured — the §2023:14.9.28.2
      *> until-phrase in its inline (Format 2) and out-of-line
      *> (Format 1) positions, and the varying-phrase, which prints the
      *> WITH TEST bracket of its own.
      *>
      *> The VARYING legs also print the induction variable.
      *> §2023:14.9.28.4 GR13a sets it to 9 first; GR13 d) then leaves it
      *> with "the value it contained when condition-1 was evaluated"
      *> and GR13 b) with "the value it contained at the completion of
      *> the execution of the specified set of statements" — the body
      *> never touches it, so every leg ends at 9 and the difference
      *> between the arms is the COUNT alone.
      *>
      *> The rule is worded identically in COBOL-85/2002/2014/2023 and
      *> nothing here is edition-conditioned, so one 2023 program
      *> discharges the whole edition window.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFTB0185.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G       PIC 9    VALUE 1.
       01 CA-DEF  PIC 9    VALUE 0.
       01 CA-BEF  PIC 9    VALUE 0.
       01 CA-AFT  PIC 9    VALUE 0.
       01 CB-DEF  PIC 9    VALUE 0.
       01 CB-BEF  PIC 9    VALUE 0.
       01 CB-AFT  PIC 9    VALUE 0.
       01 CC-DEF  PIC 9    VALUE 0.
       01 CC-BEF  PIC 9    VALUE 0.
       01 CC-AFT  PIC 9    VALUE 0.
       01 I1      PIC 9(3) VALUE 0.
       01 I2      PIC 9(3) VALUE 0.
       01 I3      PIC 9(3) VALUE 0.
       01  CA-DEF-E PIC X.
       01  CA-BEF-E PIC X.
       01  CA-AFT-E PIC X.
       01  CB-DEF-E PIC X.
       01  CB-BEF-E PIC X.
       01  CB-AFT-E PIC X.
       01  CC-DEF-E PIC X.
       01  CC-BEF-E PIC X.
       01  CC-AFT-E PIC X.
       01  I1-E PIC ZZ9.
       01  I2-E PIC ZZ9.
       01  I3-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
      *> Carrier A — the INLINE until-phrase (§2023:14.9.28.2 Format 2).
      *> G is 1 and no body touches it, so G = 1 is true at entry.
           PERFORM UNTIL G = 1
               ADD 1 TO CA-DEF
           END-PERFORM.
           PERFORM WITH TEST BEFORE UNTIL G = 1
               ADD 1 TO CA-BEF
           END-PERFORM.
           PERFORM WITH TEST AFTER UNTIL G = 1
               ADD 1 TO CA-AFT
           END-PERFORM.
           MOVE CA-DEF TO CA-DEF-E
           MOVE CA-BEF TO CA-BEF-E
           MOVE CA-AFT TO CA-AFT-E
           DISPLAY "SR1-INLINE DEF=" CA-DEF-E " BEF=" CA-BEF-E
               " AFT=" CA-AFT-E.
      *> Carrier B — the OUT-OF-LINE until-phrase (§2023:14.9.28.2
      *> Format 1). Each target is a paragraph of its own, so
      *> §2023:14.9.28.4 GR5a returns after its single statement.
           PERFORM BUMP-B-DEF UNTIL G = 1.
           PERFORM BUMP-B-BEF WITH TEST BEFORE UNTIL G = 1.
           PERFORM BUMP-B-AFT WITH TEST AFTER UNTIL G = 1.
           MOVE CB-DEF TO CB-DEF-E
           MOVE CB-BEF TO CB-BEF-E
           MOVE CB-AFT TO CB-AFT-E
           DISPLAY "SR1-OUTLIN DEF=" CB-DEF-E " BEF=" CB-BEF-E
               " AFT=" CB-AFT-E.
      *> Carrier C — the varying-phrase. The induction variable starts
      *> at 9 and 9 > 5 is already true at entry, so the same
      *> 0 / 0 / 1 split applies.
           PERFORM VARYING I1 FROM 9 BY 1 UNTIL I1 > 5
               ADD 1 TO CC-DEF
           END-PERFORM.
           PERFORM WITH TEST BEFORE VARYING I2 FROM 9 BY 1
                   UNTIL I2 > 5
               ADD 1 TO CC-BEF
           END-PERFORM.
           PERFORM WITH TEST AFTER VARYING I3 FROM 9 BY 1
                   UNTIL I3 > 5
               ADD 1 TO CC-AFT
           END-PERFORM.
           MOVE CC-DEF TO CC-DEF-E
           MOVE CC-BEF TO CC-BEF-E
           MOVE CC-AFT TO CC-AFT-E
           DISPLAY "SR1-VARYNG DEF=" CC-DEF-E " BEF=" CC-BEF-E
               " AFT=" CC-AFT-E.
           MOVE I1 TO I1-E
           MOVE I2 TO I2-E
           MOVE I3 TO I3-E
           DISPLAY "SR1-VARY-I DEF=" I1-E " BEF=" I2-E " AFT=" I3-E.
           EXIT PROGRAM.

       BUMP-B-DEF.
           ADD 1 TO CB-DEF.
       BUMP-B-BEF.
           ADD 1 TO CB-BEF.
       BUMP-B-AFT.
           ADD 1 TO CB-AFT.
       END PROGRAM L1PFTB0185.
      *>--- test
      *> id: w85_l1_perform_thru_through_equivalent
      *> rules: [1985-SR-VI.6.21.3-6]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_perform_thru_through_equivalent, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.6.21.3 SR6 "The words THROUGH and THRU are
      *>     equivalent."
      *> ISO §2023:14.9.28.3 SR10 — "The words THROUGH and THRU are
      *> equivalent." (FORMAT 1.)
      *>
      *> A rule that states an EQUIVALENCE is directly testable: write
      *> the construct both ways over the same paragraphs and assert
      *> the two results are identical. That is a stronger assertion
      *> than pinning one answer, because it fails if EITHER spelling
      *> drifts. ⛔ Each line also PRINTS the shared value, so the
      *> assertion cannot pass VACUOUSLY — two ranges that both ran
      *> nothing, or both ran the whole source unit, would still print
      *> "OK", and the printed value is what makes that visible.
      *>
      *> The paragraphs add distinct decimal weights (100 / 10 / 1), so
      *> the printed total NAMES the paragraphs that ran:
      *>   FULL  P1 THRU P3 -> 111 (all three; §2023:14.9.28.4 GR5b
      *>         returns "after the last statement of procedure-name-2")
      *>   PART  P1 THRU P2 -> 110 (P3 must NOT run — a range that
      *>         ran to the end of the source unit would print 111)
      *>   LOOP  Q1 THRU Q2 UNTIL K > 2 — the range combined with the
      *>         Format-1 until-phrase, so the equivalence is asserted
      *>         where the range is RE-ENTERED. Q2 bumps K, so
      *>         §2023:14.9.28.4 GR10 gives three passes before K > 2 holds:
      *>         3 x 110 = 330.
      *>
      *> The rule is worded identically in COBOL-85/2002/2014/2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFTH1085.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TGT  PIC 9(4) VALUE 0.
       01 R-FT PIC 9(4) VALUE 0.
       01 R-FH PIC 9(4) VALUE 0.
       01 R-PT PIC 9(4) VALUE 0.
       01 R-PH PIC 9(4) VALUE 0.
       01 R-LT PIC 9(4) VALUE 0.
       01 R-LH PIC 9(4) VALUE 0.
       01 K    PIC 9(2) VALUE 0.
       01  R-FT-E PIC ZZZ9.
       01  R-FH-E PIC ZZZ9.
       01  R-PT-E PIC ZZZ9.
       01  R-PH-E PIC ZZZ9.
       01  R-LT-E PIC ZZZ9.
       01  R-LH-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
      *> The FULL range, both spellings.
           MOVE 0 TO TGT.
           PERFORM P1 THRU P3.
           MOVE TGT TO R-FT.
           MOVE 0 TO TGT.
           PERFORM P1 THROUGH P3.
           MOVE TGT TO R-FH.
           IF R-FT = R-FH
               MOVE R-FT TO R-FT-E
               DISPLAY "SR10-FULL=OK " R-FT-E
           ELSE
               MOVE R-FT TO R-FT-E
               MOVE R-FH TO R-FH-E
               DISPLAY "SR10-FULL=BAD " R-FT-E " " R-FH-E
           END-IF.
      *> A range that STOPS SHORT, both spellings.
           MOVE 0 TO TGT.
           PERFORM P1 THRU P2.
           MOVE TGT TO R-PT.
           MOVE 0 TO TGT.
           PERFORM P1 THROUGH P2.
           MOVE TGT TO R-PH.
           IF R-PT = R-PH
               MOVE R-PT TO R-PT-E
               DISPLAY "SR10-PART=OK " R-PT-E
           ELSE
               MOVE R-PT TO R-PT-E
               MOVE R-PH TO R-PH-E
               DISPLAY "SR10-PART=BAD " R-PT-E " " R-PH-E
           END-IF.
      *> The range under an until-phrase, both spellings.
           MOVE 0 TO TGT.
           MOVE 0 TO K.
           PERFORM Q1 THRU Q2 UNTIL K > 2.
           MOVE TGT TO R-LT.
           MOVE 0 TO TGT.
           MOVE 0 TO K.
           PERFORM Q1 THROUGH Q2 UNTIL K > 2.
           MOVE TGT TO R-LH.
           IF R-LT = R-LH
               MOVE R-LT TO R-LT-E
               DISPLAY "SR10-LOOP=OK " R-LT-E
           ELSE
               MOVE R-LT TO R-LT-E
               MOVE R-LH TO R-LH-E
               DISPLAY "SR10-LOOP=BAD " R-LT-E " " R-LH-E
           END-IF.
           EXIT PROGRAM.

       P1.
           ADD 100 TO TGT.
       P2.
           ADD 10 TO TGT.
       P3.
           ADD 1 TO TGT.
       Q1.
           ADD 100 TO TGT.
       Q2.
           ADD 10 TO TGT.
           ADD 1 TO K.
       END PROGRAM L1PFTH1085.
