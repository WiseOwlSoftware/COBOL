      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5825_when_exception_open_mode_opened
      *> rules: [GR-14.9.28.4-17, GR-14.9.49.4-6]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5825 review finding R1-1. A WHEN EXCEPTION INPUT | OUTPUT | I-O | EXTEND phrase
      *> is matched by the rules of the USE statement (§2023:14.9.28.4 GR17: "The rules for
      *> determining a match are specified in General rules 3a to 3g of the USE statement"), and
      *> the mode rules of that statement apply to a file open in the mode or in the process of
      *> being opened in it (§2023:14.9.49.4 GR6b: "for any file open in the input mode or in the
      *> process of being opened in the input mode").
      *> DERIVATION. F is open INPUT. OPEN OUTPUT F fails '41' (§2023:9.1.13.7 GR1), an EC-I-O
      *>   condition raised for a file that IS open in the input mode and is being opened in the
      *>   output mode. So the WHEN EXCEPTION INPUT phrase matches by the opened mode, and the
      *>   WHEN EXCEPTION EXTEND phrase, written first, matches neither mode and does not run.
      *>   The 41 is fatal; RESUME NEXT STATEMENT continues after the OPEN.
      *> EDITIONS: 2023 only; the exception-checking PERFORM is a 2023 facility.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5825WE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5825we.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
       >>TURN EC-ALL CHECKING ON
           PERFORM
               OPEN OUTPUT F
               DISPLAY "AFTER-OPEN " F-ST
           WHEN EXCEPTION EXTEND
               DISPLAY "EXTEND-MODE " F-ST
           WHEN EXCEPTION INPUT
               DISPLAY "INPUT-MODE " F-ST
               RESUME NEXT STATEMENT
           END-PERFORM
           CLOSE F
           GOBACK.
       END PROGRAM PB5825WE.
      *>--- test
      *> id: l1_perform_f3_turn_after_end_perform
      *> rules: [GR-14.9.28.4-22]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.4 GR22 — what checking survives an
      *> exception-checking (Format 3) PERFORM. Three sentences, and
      *> each is measured on the statement AFTER END-PERFORM:
      *>   (1) "If WHEN is specified and an exception condition was
      *>       raised and checking for that exception condition was
      *>       enabled by a TURN directive before the execution of the
      *>       PERFORM statement, that checking remains enabled."
      *>   (2) "If there is a TURN directive within the range of the
      *>       PERFORM statement, the checking for that TURN directive
      *>       is retained."
      *>   (3) "Otherwise, any checking for an exception condition
      *>       specified in a WHEN phrase is not enabled."
      *>
      *> ⛔ SENTENCE (2) IS DELIBERATELY NOT EXERCISED, AND CANNOT BE.
      *> §2023:7.3.25.3 SR5: "A TURN directive shall not be specified
      *> within an exception processing PERFORM statement." That ban
      *> is whole-statement — imperative-statement-1 INCLUDED — which
      *> is owner decision D20; the sibling bans read the same way
      *> (§2023:7.3.20.3 SR4 for POP, §2023:7.3.22.3 SR4 for PUSH). So a >>TURN
      *> written lexically inside this statement is illegal source and
      *> has no place in a golden. Nor can a directive in a paragraph
      *> performed FROM imperative-statement-1 stand in: TURN is
      *> scoped over the sequence of source lines (§2023:7.3.25.4 GR6/GR8),
      *> so one written after this PERFORM never reaches the statement
      *> following END-PERFORM, and one written before it is sentence
      *> (1)'s antecedent rather than sentence (2)'s.
      *>
      *> ⛔ BOTH ARMS USE THE SAME PROBE, so they differ only in their
      *> directive context. The probe is a STRING whose pointer passes
      *> the receiver (§2023:14.9.43.4 GR8b sets EC-OVERFLOW-STRING,
      *> which Table 13 marks NF) written with NO ON OVERFLOW phrase,
      *> so §2023:14.6.13.1.4 falls through items 1-3 to item 4 and
      *> execution simply continues — no declarative and no abnormal
      *> termination, whatever the answer is.
      *>
      *> The observable is FUNCTION EXCEPTION-STATUS, "a 31-character,
      *> left-justified, alphanumeric character string that is the
      *> exception-name … associated with the last exception status"
      *> (§2023:15.33.3 RV1). Immediately before each probe a MARKER PERFORM
      *> raises a distinct EC-USER- name, which sets the last exception
      *> status (§2023:14.6.13.1.1); the probe then either OVERWRITES it —
      *> checking was enabled, the condition was raised — or leaves it
      *> standing, because §2023:14.6.13.1.1 says "if checking for an
      *> exception that occurs is not enabled, no exception condition
      *> is raised". So the printed name IS the answer, and neither
      *> outcome is the absence of output.
      *>
      *> ARM ORDER IS LOAD-BEARING: a TURN directive governs the source
      *> lines that FOLLOW it (§2023:7.3.25.4 GR6), so arm C must precede
      *> the one and only >>TURN in this file.
      *>   C — no directive anywhere yet. §2023:14.9.28.4 GR14 supplies the
      *>       implicit enable over imperative-statement-1 (C-WHEN
      *>       proves it fired) and the matching implicit TURN … OFF
      *>       immediately preceding END-PERFORM; sentence (3) then
      *>       governs, so the probe raises nothing and the marker
      *>       name stands.
      *>   A — a pre-PERFORM >>TURN … ON. Arm C left checking OFF, so
      *>       this is the genuine first enable, and the exception
      *>       raised inside is that very one — sentence (1)'s exact
      *>       antecedent: the probe raises.
      *>
      *> EDITION: the exception-checking PERFORM is new in COBOL-2023
      *> (Annex E.3.3 item 36), so 2023 is the whole edition window.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFG22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
      *> ---- ARM C — sentence (3). No TURN directive precedes this.
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
               DISPLAY "C-WHEN"
           END-PERFORM.
           PERFORM
               RAISE EXCEPTION EC-USER-MARKC
           WHEN EC-USER-MARKC
               CONTINUE
           END-PERFORM.
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D.
           DISPLAY "C-AFTER=[" FUNCTION EXCEPTION-STATUS "]".
      *> ---- ARM A — sentence (1).
       >>TURN EC-OVERFLOW-STRING CHECKING ON
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
               DISPLAY "A-WHEN"
           END-PERFORM.
           PERFORM
               RAISE EXCEPTION EC-USER-MARKA
           WHEN EC-USER-MARKA
               CONTINUE
           END-PERFORM.
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D.
           DISPLAY "A-AFTER=[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
       END PROGRAM L1PFG22.
      *>--- test
      *> id: pb440_perform_range_composition
      *> rules: [GR-14.9.28.4-4, GR-14.9.28.4-5, GR-14.9.28.4-6, GR-14.9.28.4-8, GR-14.9.28.4-9]
      *> accept: [85, 2002, 2014, 2023]
      *>---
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
       PROGRAM-ID. PB440RANGECOMP.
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
       END PROGRAM PB440RANGECOMP.
      *>--- test
      *> id: pb440_perform_empty_range_85
      *> rules: [GR-14.9.28.4-4, GR-14.9.28.4-5, GR-14.9.28.4-8, GR-14.9.28.4-9, GR-14.9.28.4-13, 1985-GR-II.6.5.1-2, 1985-GR-VI.6.21.4-3, 1985-GR-VI.6.21.4-4, 1985-GR-VI.6.21.4-6, 1985-GR-VI.6.21.4-7]
      *> accept: [85]
      *>---
      *> kb/Work PB440 - PERFORM of an EMPTY procedure range, at --std 85. The full derivation and both
      *> measured arms are in conformance-suite/cases/14.9.28-PERFORM/pb440_perform_empty_range_2023.cob; this is the 85
      *> WITNESS, because the rule is edition-INDEPENDENT and the defect had no edition arm.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.4.2  - "A section consists of a section header followed by zero, one, or more successive
      *>            paragraphs", so EMPTY-SEC is legal and 14.9.28.4 GR4's specified set is empty.
      *> GR4     - "An inline PERFORM statement and an out-of-line PERFORM statement function identically";
      *>            the inline twin of the VARYING phrase is in the 2002, 2014 and 2023 witnesses only, because
      *>            an inline PERFORM's AFTER phrase is a COBOL-2002 relaxation (2002 Annex F.2 item 91,
      *>            kb/Work PB4305), so this 85 witness keeps the out-of-line form alone.
      *> GR13 a) - all induction variables are set to their initialization values BEFORE any transfer, so
      *>            VALUE 7 is erased: A=1,B=1 at entry.
      *> GR13 e) - B walks 1,2,3 and resets to 1 as A is augmented; the statement ends with A=4, B=1.
      *> GR5     - an empty set has no first statement, so no transfer takes place and TAIL-SEC never runs;
      *>            GR8 (the set executed once) and GR9 (three times) both leave N=0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440EMPTY85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 7.
       01 C PIC 9 VALUE 7.
       01 D PIC 9 VALUE 7.
       01 N PIC 9 VALUE 0.
       01  A-E PIC X.
       01  B-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           PERFORM EMPTY-SEC
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY "OUTOFLINE A=" A-E " B=" B-E
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC
           MOVE N TO N-E
           DISPLAY "THRUBASIC N=" N-E
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC 3 TIMES
           MOVE N TO N-E
           DISPLAY "THRUTIMES N=" N-E
           EXIT PROGRAM.
       EMPTY-SEC SECTION.
       TAIL-SEC SECTION.
       TAIL-P.
           ADD 1 TO N.
       END PROGRAM PB440EMPTY85.
      *>--- test
      *> id: pb440_sort_procedure_range
      *> rules: [GR-14.9.28.4-6, GR-14.9.40.4-11, GR-14.9.40.4-14]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB440 (sibling) - a SORT INPUT PROCEDURE range is resolved by the SAME procedure resolver
      *> as PERFORM, so it inherited the same defect: the emitter decoded "is this range empty?" as
      *> `Start <= End`, which is ALSO true of a legal INVERTED range, and dropped the whole procedure.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> SORT 1 - INPUT PROCEDURE IS IN-B THRU IN-A, where IN-A physically PRECEDES IN-B. 14.9.28.4 GR6,
      *>   which governs the identically-composed PERFORM range, says "There is no necessary relationship
      *>   between procedure-name-1 and procedure-name-2 except that a consecutive sequence of operations is
      *>   to be executed beginning at the procedure named procedure-name-1 and ending with the execution of
      *>   the procedure named procedure-name-2" - so an inverted range is legal and is reached by the GO TO
      *>   written in IN-B. 14.9.40.4 GR11: "The compiler inserts a return mechanism after the last statement
      *>   in the input procedure", which is IN-A's fall-through. The procedure therefore RELEASES C, A, B,
      *>   and 14.9.40.4 GR8 a) - "If the contents of the corresponding key data items are not equal and the
      *>   key is associated with the ASCENDING phrase, the record containing the key data item with the lower
      *>   value is returned first" - orders them:
      *>       OUT=A / OUT=B / OUT=C.
      *>   Before the fix the whole input procedure was skipped and NO record was released at all.
      *> SORT 2 - INPUT PROCEDURE IS EMPTY-IN, a section with zero paragraphs (14.4.2). There is no first
      *>   statement to transfer to, so nothing is released and the output procedure returns no record:
      *>       EMPTYIN CNT=0.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440SORTRANGE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "pb440sortrange.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S-FILE.
       01  S-REC.
           05  S-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  W-EOF PIC X VALUE "N".
       01  W-CNT PIC 9 VALUE 0.
       01  W-CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN.
           SORT S-FILE ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-B THRU IN-A
               OUTPUT PROCEDURE IS OUT-P.
           MOVE "N" TO W-EOF
           SORT S-FILE ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS EMPTY-IN
               OUTPUT PROCEDURE IS COUNT-P.
           MOVE W-CNT TO W-CNT-E
           DISPLAY "EMPTYIN CNT=" W-CNT-E
           EXIT PROGRAM.
       IN-SECT SECTION.
       IN-A.
           EXIT.
       IN-B.
           MOVE "C" TO S-REC
           RELEASE S-REC
           MOVE "A" TO S-REC
           RELEASE S-REC
           MOVE "B" TO S-REC
           RELEASE S-REC
           GO TO IN-A.
       OUT-SECT SECTION.
       OUT-P.
           PERFORM UNTIL W-EOF = "Y"
               RETURN S-FILE AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "OUT=" S-REC
               END-RETURN
           END-PERFORM.
       COUNT-SECT SECTION.
       COUNT-P.
           PERFORM UNTIL W-EOF = "Y"
               RETURN S-FILE AT END MOVE "Y" TO W-EOF
                   NOT AT END ADD 1 TO W-CNT
               END-RETURN
           END-PERFORM.
       EMPTY-IN SECTION.
       END PROGRAM PB440SORTRANGE.
      *>--- test
      *> id: l1_perform_test_before_default
      *> rules: [SR-14.9.28.3-1]
      *> accept: [85, 2002, 2023]
      *>---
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
       PROGRAM-ID. L1PFTB01.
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
       END PROGRAM L1PFTB01.
      *>--- test
      *> id: l1_perform_thru_through_equivalent
      *> rules: [SR-14.9.28.3-10]
      *> accept: [85, 2002, 2014, 2023]
      *>---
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
       PROGRAM-ID. L1PFTH10.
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
       END PROGRAM L1PFTH10.
      *>--- test
      *> id: pb433_perform_range_one_declarative_section
      *> rules: [SR-14.9.28.3-11, 1985-SR-VI.6.21.3-11]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.28.3 SR11, whole: "When procedure-name-1 and procedure-name-2 are both specified and either
      *> is the name of a procedure in the declaratives portion of the procedure division, both shall be
      *> procedure-names in the same declarative section."
      *>
      *> The POSITIVE side of that rule — the three shapes it does NOT forbid — so the COBOL2186 screen
      *> (kb/Work PB433) cannot be written as "any PERFORM that touches the declaratives". The rule is unchanged
      *> from X3.23-1985, so 85 is its introducing edition and this golden is written here.
      *>
      *> LEG 1 — PERFORM D-P1 THRU D-P3, both ends procedures of the SAME declarative section. SR11's antecedent
      *> is true (both names specified, both in the declaratives portion) and its requirement is met, so the
      *> statement conforms and §2023:14.9.28.4 GR4 defines the set: "all statements beginning with the first
      *> statement of procedure-name-1 and ending with the last statement of procedure-name-2" — D-P1, D-P2 and
      *> D-P3 in that order, 1 + 10 + 100. It FAILS if the SR11 screen refuses a legal range (over-rejection), or
      *> if the range stops short of D-P3 (GR4's end is procedure-name-2's LAST statement).
      *>
      *> LEG 2 — PERFORM D-SEC, ONE procedure-name naming a whole declarative section. SR11 is conditioned on
      *> "procedure-name-1 and procedure-name-2 are BOTH specified", so it says nothing here; §2023:14.9.49.3 SR4
      *> ("Procedure-names within a declarative section may be referenced ... in a nondeclarative procedure only
      *> with a PERFORM statement") is what makes the reference legal. The set is the section's own paragraph
      *> range (§2023:14.9.28.4 GR4 with §2023:14.9.49.3 SR1 — the USE sentence is not part of the use procedure's
      *> statements), so again 1 + 10 + 100. It FAILS if a one-name PERFORM is dragged into the SR11 screen.
      *>
      *> LEG 3 — PERFORM MAIN-A THRU MAIN-B, both ends NONdeclarative. SR11's antecedent is false, so the range
      *> is unconstrained by it: 5 + 50. It FAILS if the screen tests "is this a THRU range" rather than "is
      *> either end in the declaratives portion".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB433DECLRANGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb433-decl-range.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-P1.
           ADD 1 TO N.
       D-P2.
           ADD 10 TO N.
       D-P3.
           ADD 100 TO N.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           PERFORM D-P1 THRU D-P3
           MOVE N TO N-E
           DISPLAY "L1=" N-E
           MOVE 0 TO N
           PERFORM D-SEC
           MOVE N TO N-E
           DISPLAY "L2=" N-E
           MOVE 0 TO N
           PERFORM MAIN-A THRU MAIN-B
           MOVE N TO N-E
           DISPLAY "L3=" N-E
           EXIT PROGRAM.
       MAIN-A.
           ADD 5 TO N.
       MAIN-B.
           ADD 50 TO N.
       END PROGRAM PB433DECLRANGE.
      *>--- test
      *> id: l1-perform-f3-sr14-file-repeat-bare
      *> rules: [SR-14.9.28.3-14]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR14 — "If file-name-1 or file-name-2 is
      *> specified in a WHEN phrase, it shall not be specified more
      *> than once in any of the WHEN phrases within the scope of a
      *> format 3 PERFORM statement unless all such instances are
      *> specified in conjunction with an exception-name."
      *> F1 is specified in TWO WHEN phrases and NEITHER instance is
      *> paired with an exception-name, so the licensing clause does
      *> not apply and the statement is illegal.
      *> The licence half is pinned by
      *> conformance:cases/14.9.28-PERFORM/l1_perform_f3_when_file_repeat_licensed.
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36), so below 2023 the whole
      *> format is rejected by the construct gate with a different
      *> diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFN14A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfn14a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EXCEPTION F1
               CONTINUE
           WHEN EXCEPTION F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1-perform-f3-sr14-file-repeat-cross-form
      *> rules: [SR-14.9.28.3-14]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR14 — the CROSS-FORM occurrence. The rule
      *> opens "If file-name-1 OR file-name-2 is specified in a WHEN
      *> phrase, IT shall not be specified more than once in any of the
      *> WHEN phrases … unless ALL such instances are specified in
      *> conjunction with an exception-name." The pronoun is the FILE,
      *> not the grammar arm that produced it, so an occurrence as
      *> file-name-1 (the WHEN EXCEPTION {file-name-1}… arm) and an
      *> occurrence as file-name-2 (the exception-name FILE arm) are
      *> two occurrences of the same file — and because the first
      *> carries no exception-name, "all such instances" is false and
      *> the licence does not apply.
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFN14B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfn14b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EXCEPTION F1
               CONTINUE
           WHEN EC-I-O-AT-END FILE F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1-perform-f3-sr14-file-repeat-same-phrase
      *> rules: [SR-14.9.28.3-14]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR14 — one phrase against ITSELF. The counting
      *> domain the rule states is "in any of the WHEN phrases within
      *> the scope of a format 3 PERFORM statement", which is the
      *> statement's phrases taken together; two occurrences inside a
      *> single WHEN EXCEPTION file-name list are therefore still "more
      *> than once", and neither is paired with an exception-name, so
      *> the licensing clause does not apply.
      *> This case is what separates a per-STATEMENT census from a
      *> per-PHRASE one — a check that compared phrases pairwise would
      *> accept it.
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFN14C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfn14c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EXCEPTION F1 F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1_perform_f3_when_file_repeat_licensed
      *> rules: [SR-14.9.28.3-14]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR14 — "If file-name-1 or file-name-2 is
      *> specified in a WHEN phrase, it shall not be specified more
      *> than once in any of the WHEN phrases within the scope of a
      *> format 3 PERFORM statement UNLESS all such instances are
      *> specified in conjunction with an exception-name."
      *>
      *> The rule has TWO halves and a check that only counts would
      *> pass one and break the other. This golden pins the LICENCE
      *> half — the file F1 appears in TWO WHEN phrases and EVERY
      *> instance is paired with an exception-name, so the statement is
      *> legal and must COMPILE AND RUN. The prohibiting half is
      *> tests/conformance/negative/l1-perform-f3-sr14-* (three
      *> rejects: bare in both phrases, the cross-form pairing, and
      *> two occurrences inside one phrase).
      *>
      *> SR15 is separately satisfied — each of the three
      *> exception-names appears exactly once.
      *>
      *> The observable is a THIRD WHEN, on a user-defined exception
      *> raised by imperative-statement-1, so the program's output does
      *> not depend on any file ever being opened: F1 is SELECTed and
      *> never touched, which is what keeps the run deterministic.
      *> §2023:14.6.13.1.1 makes every user-defined exception nonfatal, so
      *> §2023:14.9.28.4 GR20 returns execution to the end of the PERFORM
      *> and SR14-AFTER is reached.
      *>
      *> EDITION: the exception-checking PERFORM is new in COBOL-2023
      *> (Annex E.3.3 item 36 — "An exception checking variant of
      *> this statement has been added"), so 2023 is the whole
      *> edition window for this rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFS14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfs14.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               RAISE EXCEPTION EC-USER-SRONEFOUR
           WHEN EC-I-O-AT-END FILE F1
               DISPLAY "SR14-ATEND"
           WHEN EC-I-O-PERMANENT-ERROR FILE F1
               DISPLAY "SR14-PERM"
           WHEN EC-USER-SRONEFOUR
               DISPLAY "SR14-LICENSED"
           END-PERFORM.
           DISPLAY "SR14-AFTER".
           GOBACK.
       END PROGRAM L1PFS14.
