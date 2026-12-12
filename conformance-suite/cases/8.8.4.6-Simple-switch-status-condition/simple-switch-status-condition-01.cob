      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1464_parenthesized_bare_conditions
      *> rules: [FMT-8.8.4.6.2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1464. ISO 1989:2023 8.8.4.2.1: "The inclusion in parentheses of simple conditions does not change
      *> the simple condition truth value." A condition-name (8.8.4.2.7 rule 2) and a switch-status condition-name
      *> (8.8.4.6) are simple conditions, so `(X1)` and `(S1-OFF)` are those conditions and mean what X1 and S1-OFF
      *> mean. The grammar reads a parenthesized bare word as a parenthesized ARITHMETIC operand, and the bare-operand
      *> classifier did not look through the parentheses, so every one of these drew COBOL2318 in every edition.
      *>   cite.py --check 8.8.4.2.1 "The inclusion in parentheses of simple conditions does not change the simple
      *>     condition truth value" -> OK
      *> X = 1 and X1 is true for 1; the switch is OFF by default (its OFF STATUS name is true, its ON STATUS name false).
      *>   (X1) T1 | NOT (X1) false F2 | ((X1)) T3 | (S1-OFF) T4 | NOT (S1-ON) T5
      *>   (X1) AND X = 1 T6 | X = 1 AND (X1) T7 | X = 2 OR (X1) T8 | EVALUATE TRUE WHEN (X1) T9
      *>   PERFORM UNTIL (X1) from X = 0 runs the body once (it makes X = 1): N=1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1464POS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS S1-ON OFF STATUS IS S1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
          88 X1 VALUE 1.
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           IF (X1) DISPLAY "T1" ELSE DISPLAY "F1".
           IF NOT (X1) DISPLAY "T2" ELSE DISPLAY "F2".
           IF ((X1)) DISPLAY "T3" ELSE DISPLAY "F3".
           IF (S1-OFF) DISPLAY "T4" ELSE DISPLAY "F4".
           IF NOT (S1-ON) DISPLAY "T5" ELSE DISPLAY "F5".
           IF (X1) AND X = 1 DISPLAY "T6" ELSE DISPLAY "F6".
           IF X = 1 AND (X1) DISPLAY "T7" ELSE DISPLAY "F7".
           IF X = 2 OR (X1) DISPLAY "T8" ELSE DISPLAY "F8".
           EVALUATE TRUE
              WHEN (X1) DISPLAY "T9"
              WHEN OTHER DISPLAY "F9"
           END-EVALUATE.
           MOVE 0 TO X.
           PERFORM UNTIL (X1)
              ADD 1 TO X
              ADD 1 TO N
           END-PERFORM.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           EXIT PROGRAM.
       END PROGRAM PB1464POS.
      *>--- test
      *> id: pb400_evaluate_condition_subject_forms
      *> rules: [GR-8.8.4.6.3-1, GR-14.9.13.4-4, GR-14.9.39.4-5, FMT-8.8.4.6.2]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.13.3 SR10 Table 15 marks subject=Condition × object=TRUE-or-FALSE
      *> permissible (and its transpose, subject=TRUE-or-FALSE × object=Condition),
      *> §2023:14.9.13.4 GR3e assigns "any selection subject specified by condition-1 …
      *> a truth value according to the rules for evaluating conditional expressions",
      *> and GR4 a) 4. selects the WHEN whose TRUE/FALSE matches that truth value.
      *>
      *> THREE spellings are condition-1, and all three shall behave identically in
      *> both positions: a level-88 condition-name (§2023:8.8.4.2.7 GR2 — "the bare
      *> condition-name … is a complete condition"), a SWITCH-STATUS condition-name
      *> (§2023:8.8.4.6), and the subject's own class test.  The switch spelling is the one
      *> the compiler used to refuse as "an identifier" on the SUBJECT side alone while
      *> accepting it as an OBJECT (kb/Work PB400) — two per-side classifiers, one arm
      *> fixed.  §2023:14.9.39.4 GR5 fixes what SET … TO ON does: the external switch is
      *> modified "such that the truth value resultant from evaluation of a
      *> condition-name associated with that switch will reflect an on status".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB400CSUBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SWM-A
               ON STATUS IS SW-ON
               OFF STATUS IS SW-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-CODE PIC 9 VALUE 1.
          88 W-VALID VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
      *> A level-88 as the SUBJECT, then in the transposed cell as the OBJECT.
           EVALUATE W-VALID
               WHEN TRUE
                   DISPLAY "L88-SUBJ=T"
               WHEN FALSE
                   DISPLAY "L88-SUBJ=F"
           END-EVALUATE.
           EVALUATE TRUE
               WHEN W-VALID
                   DISPLAY "L88-OBJ=T"
               WHEN OTHER
                   DISPLAY "L88-OBJ=F"
           END-EVALUATE.
           MOVE 2 TO W-CODE.
           EVALUATE W-VALID
               WHEN TRUE
                   DISPLAY "L88-OFF-SUBJ=T"
               WHEN FALSE
                   DISPLAY "L88-OFF-SUBJ=F"
           END-EVALUATE.
      *> A SWITCH-STATUS condition-name in the identical positions.
           SET SWM-A TO ON.
           EVALUATE SW-ON
               WHEN TRUE
                   DISPLAY "SWON-SUBJ=T"
               WHEN FALSE
                   DISPLAY "SWON-SUBJ=F"
           END-EVALUATE.
           EVALUATE SW-OFF
               WHEN TRUE
                   DISPLAY "SWOFF-SUBJ=T"
               WHEN FALSE
                   DISPLAY "SWOFF-SUBJ=F"
           END-EVALUATE.
           EVALUATE TRUE
               WHEN SW-ON
                   DISPLAY "SWON-OBJ=T"
               WHEN OTHER
                   DISPLAY "SWON-OBJ=F"
           END-EVALUATE.
           SET SWM-A TO OFF.
           EVALUATE SW-ON
               WHEN TRUE
                   DISPLAY "SWON2-SUBJ=T"
               WHEN FALSE
                   DISPLAY "SWON2-SUBJ=F"
           END-EVALUATE.
      *> The subject's own CLASS TEST — the third spelling of the same column.
           EVALUATE W-CODE NUMERIC
               WHEN TRUE
                   DISPLAY "CLASS-SUBJ=T"
               WHEN FALSE
                   DISPLAY "CLASS-SUBJ=F"
           END-EVALUATE.
      *> Table 15 marks Condition x Condition permissible as well (the Condition ROW is
      *> 'Y' under BOTH the Condition and the TRUE-or-FALSE column), and §2023:14.9.13.4
      *> GR4 a) 3. and a) 4. state that cell's analysis in one shared sentence: "If the
      *> truth value of the selection subject and selection object match, the result of
      *> the analysis is true.  If they do not match, the result is false."  GR3 e) is
      *> what makes it meaningful for a condition-1 subject -- "any selection subject
      *> specified by condition-1 is assigned a truth value".  All three combinations
      *> below are reached from the state the preceding blocks left: W-CODE is 2 (so
      *> W-VALID is false) and the switch is OFF (so SW-ON is false).
           EVALUATE W-VALID
               WHEN SW-ON
                   DISPLAY "CC-FF=MATCH"
               WHEN OTHER
                   DISPLAY "CC-FF=NOMATCH"
           END-EVALUATE.
           SET SWM-A TO ON.
           EVALUATE W-VALID
               WHEN SW-ON
                   DISPLAY "CC-FT=MATCH"
               WHEN OTHER
                   DISPLAY "CC-FT=NOMATCH"
           END-EVALUATE.
           MOVE 1 TO W-CODE.
           EVALUATE W-VALID
               WHEN SW-ON
                   DISPLAY "CC-TT=MATCH"
               WHEN OTHER
                   DISPLAY "CC-TT=NOMATCH"
           END-EVALUATE.
      *> The subject's CLASS TEST is condition-1 in that cell too: W-CODE is 1, so it is
      *> NUMERIC and W-VALID is true -- the truth values match.
           EVALUATE W-CODE NUMERIC
               WHEN W-VALID
                   DISPLAY "CLSCC=MATCH"
               WHEN OTHER
                   DISPLAY "CLSCC=NOMATCH"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB400CSUBJ.
      *>--- test
      *> id: l1_search_when_condition_forms
      *> rules: [GR-8.8.4.6.3-1, SR-14.9.37.3-6, FMT-8.8.4.6.2]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.37.3 SR6 — "Condition-1 may be any conditional
      *> expression evaluated as specified in 8.8.4, Conditional
      *> expressions." SR6 is a PERMISSION, so its testable content is
      *> BREADTH: one Format-1 SEARCH per §2023:8.8.4 sub-form over one
      *> table, each printing the occurrence the scan stopped on
      *> (§2023:14.9.37.4 GR1a: the search index "remains set at the
      *> occurrence number that caused a WHEN condition to be
      *> satisfied"; GR4 makes the scan serial from the initial index).
      *> Table, 5 occurrences:  K = 1, 2, -3, 7, 9
      *>                        V = "abc","a1c","xyz","def","ghi"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRWCF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON
                           OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E OCCURS 5 TIMES INDEXED BY IX.
             10 WS-K PIC S9.
                88 WS-K-IS-SEVEN VALUE 7.
             10 WS-V PIC X(3).
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-K (1).
           MOVE 2 TO WS-K (2).
           MOVE -3 TO WS-K (3).
           MOVE 7 TO WS-K (4).
           MOVE 9 TO WS-K (5).
           MOVE "abc" TO WS-V (1).
           MOVE "a1c" TO WS-V (2).
           MOVE "xyz" TO WS-V (3).
           MOVE "def" TO WS-V (4).
           MOVE "ghi" TO WS-V (5).
      *> §2023:8.8.4.2 simple relation condition. Occurrence 4 holds 7.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R1=ATEND"
               WHEN WS-K(IX) = 7
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R1=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.4 simple class condition. §2023:8.8.4.4.4 3)b)2: ALPHABETIC
      *> is true only for letters and space, so "abc" IS alphabetic and
      *> "a1c" is not — NOT ALPHABETIC first holds at occurrence 2.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R2=ATEND"
               WHEN WS-V(IX) IS NOT ALPHABETIC
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R2=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.5 simple condition-name condition. Occurrence 4.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R3=ATEND"
               WHEN WS-K-IS-SEVEN (IX)
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R3=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.6 simple switch-status condition, switch OFF. §2023:8.8.4.6.3
      *> makes it false at every occurrence, so the scan runs off the
      *> end (GR4) and the AT END phrase is taken (GR1b1).
           SET SW1 TO OFF.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R4=ATEND"
               WHEN SW1-ON
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R4=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.6 again with the switch ON: true on the first
      *> evaluation, so the scan stops where it started, occurrence 1.
           SET SW1 TO ON.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R5=ATEND"
               WHEN SW1-ON
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R5=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.7 simple sign condition (§2023:8.8.4.7.4 1)b): true when the
      *> value is less than zero). Occurrence 3 holds -3.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R6=ATEND"
               WHEN WS-K(IX) IS NEGATIVE
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R6=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.10 complex negated condition. NOT (K < 7) is first true
      *> where K is 7 — occurrence 4.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R7=ATEND"
               WHEN NOT (WS-K(IX) < 7)
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R7=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.11 complex combined condition with explicit parentheses.
      *> Occurrence 4 is the only one with K > 0 and V = "def".
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R8=ATEND"
               WHEN (WS-K(IX) > 0) AND (WS-V(IX) = "def")
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R8=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.11.3 precedence: "the order of precedence of logical
      *> operators is 'NOT', 'AND', 'EXCLUSIVE-OR' or 'XOR', 'OR'", so
      *> this reads (K = 2) OR ((K = 9) AND (V = "zzz")) and occurrence
      *> 2 matches. Under the wrong grouping,
      *> ((K = 2) OR (K = 9)) AND (V = "zzz"), nothing matches and the
      *> AT END phrase would be taken instead — the legs differ.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R9=ATEND"
               WHEN WS-K(IX) = 2 OR WS-K(IX) = 9 AND WS-V(IX) = "zzz"
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R9=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.12 abbreviated combined relation condition, subject AND
      *> relational operator omitted (§2023:8.8.4.12.1 SR2). §2023:8.8.4.12.4:
      *> the last stated subject and operator are inserted, so
      *> "= 9 OR 7" is (K = 9) OR (K = 7), first true at occurrence 4.
      *> The implied insertion is load-bearing here: a compiler that
      *> DROPPED the abbreviated tail would evaluate (K = 9) alone and
      *> stop at occurrence 5, so this leg can fail.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R10=ATEND"
               WHEN WS-K(IX) = 9 OR 7
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R10=" WS-N-E
           END-SEARCH.
      *> §2023:8.8.4.12 again with the subject alone omitted (item 1):
      *> "> 0 AND > 8" is (K > 0) AND (K > 8), first true at occurrence
      *> 5, the only one holding a value above 8. A compiler that
      *> DROPPED the abbreviated tail would evaluate (K > 0) alone and
      *> stop at occurrence 1, so this leg can fail too.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "R11=ATEND"
               WHEN WS-K(IX) > 0 AND > 8
                   SET WS-N TO IX
                   MOVE WS-N TO WS-N-E
                   DISPLAY "R11=" WS-N-E
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM L1SRWCF.
