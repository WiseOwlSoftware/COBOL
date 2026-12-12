*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1066_gr14_implicit_pop_all_source_format_free
*> rules: [GR-14.9.28.4-14]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
>>SOURCE FORMAT IS FREE
*> kb/Work PB1066 (the SOURCE FORMAT half), the FREE-to-FIXED direction and THE DECISION THE RESTORED FORMAT
*> GOVERNS THE END-PERFORM LINE ITSELF. 14.9.28.4 GR14: "Immediately preceding the END PERFORM phrase, there is
*> an implicit POP ALL". A reference format is a per-line property (6.5), so the POP is a boundary BEFORE the
*> physical line that holds the phrase, and 7.3.24.3 GR1 makes a format govern "the source text ... following the
*> directive": the END-PERFORM phrase follows the POP, so it is read in the RESTORED format.
*>
*> THE PROGRAM is free form (the directive above, which 7.3.24.3 GR4 allows as the first line of either form). The
*> handler switches to FIXED and its statement is written in fixed form (column 12). END-PERFORM is written at
*> COLUMN 1, which only free form reads as a word - in fixed form its first six characters would be a sequence
*> area and its seventh an indicator. It compiles only if the POP restored FREE before that line.
*>
*> EXPECTED OUTPUT, DERIVED: the STRING into a 3-character item overflows, so the handler runs and prints H1;
*> END-PERFORM then closes the construct and L1 prints, both read in free form.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1066SF2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-D PIC X(3).
PROCEDURE DIVISION.
M-1.
PERFORM
    STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
WHEN EC-OVERFLOW-STRING
>>SOURCE FORMAT IS FIXED
           DISPLAY "H1"
END-PERFORM
DISPLAY "L1 FREE-AFTER".
STOP RUN.
*>--- test
*> id: pb441-f3-perform-below-2023
*> rules: [GR-14.9.28.4-14]
*> portable: unverified
*>---
      *> The exception-checking (Format-3) PERFORM is a COBOL-2023 introduction (Annex E.3.3 item 36), so the
      *> §2023:14.9.28.4 GR14 checking window this program's positive twin measures
      *> (conformance:cases/14.9.28-PERFORM/pb441_f3_gr14_window_emit_gated) has NO edition axis below it: the whole statement is
      *> refused at 1985, 2002 and 2014. This negative is that gate's witness — the positive golden runs only at
      *> 2023, and without this nothing would fail if the Format-3 grammar were silently admitted earlier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB441F3GATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EC-USER-DEMO
               CONTINUE
           FINALLY
               ADD 9 TO N
           END-PERFORM.
           STOP RUN.
*>--- test
*> id: pb441_f3_gr14_window_emit_gated
*> rules: [GR-14.9.28.4-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.28.4 GR14 (Format 3 PERFORM), last two sentences: "An implicit PUSH ALL followed by TURN OFF
      *> ALL is assumed at the end of imperative-statement-1. Immediately preceding the END PERFORM phrase, there
      *> is an implicit POP ALL followed by an implicit TURN directive with OFF specified for any exception
      *> conditions that were implicitly turned on before the first statement in imperative-statement-1."
      *> GR16 places imperative-statement-5 (FINALLY) inside that window — "the end of the PERFORM statement
      *> begins at imperative-statement-5" — so imp-2 (WHEN) and imp-5 (FINALLY) BOTH run with checking off, and
      *> §2023:14.6.13.1.1 then applies: "if checking for an exception that occurs is not enabled, no exception
      *> condition is raised" (NOTE 3: the results of the OPERATION are undefined — the run unit is not
      *> terminated, so nothing here displays the truncated N).
      *>
      *> N is PIC 9 and each ADD 9 makes a two-digit result, so §2023:14.7.5 no-phrase rule 4 would set the FATAL
      *> EC-SIZE-TRUNCATION — §2023:14.6.13.1.3 #5 terminates the run unit abnormally when nothing handles it. That
      *> the WHEN body and the FINALLY body both run to completion is the whole measurement.
      *>
      *> The declarative is the two-sided control: it fires EXACTLY ONCE, for the ADD written AFTER END-PERFORM,
      *> where GR14's implicit POP ALL has restored the pre-PERFORM >>TURN. If checking leaked INTO the window
      *> "DECLARATIVE=…" would print three times; if the >>TURN were inert it would print none.
      *>
      *> kb/Work PB441: imp-2/3/4 are emitted as separate pc-range cases and escaped the enclosing statement's
      *> EC region, but imp-5 is emitted INLINE — and the EC-SIZE guard is decided at EMIT time from that region,
      *> so the FINALLY ADD terminated the run unit while the identical WHEN ADD did not.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB441GR14WIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       SZ-P.
           DISPLAY "DECLARATIVE=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           PERFORM
               RAISE EXCEPTION EC-USER-DEMO
               DISPLAY "IMP1-AFTER"
           WHEN EC-USER-DEMO
               ADD 9 TO N
               DISPLAY "WHEN-DONE"
           FINALLY
               ADD 9 TO N
               DISPLAY "FINALLY-DONE"
           END-PERFORM.
           MOVE 5 TO N.
           ADD 9 TO N.
           DISPLAY "AFTER-PERFORM".
           GOBACK.
END PROGRAM PB441GR14WIN.
*>--- test
*> id: pb6260-f3-when-other-unenabled-io-below-2023
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-17]
*> portable: unverified
*>---
      *> kb/Work PB6260 - the edition gate of conformance:cases/14.9.28-PERFORM/pb6260_f3_when_other_skips_unenabled_io.
      *> The exception-checking (Format-3) PERFORM with a WHEN OTHER phrase is a COBOL-2023 introduction (Annex E.3.3
      *> item 36), so it is refused at 1985, 2002 and 2014; its positive twin runs at 2023 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6260UNGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EC-USER-DEMO
               CONTINUE
           WHEN OTHER
               ADD 9 TO N
           END-PERFORM.
           STOP RUN.
*>--- test
*> id: pb6260_f3_when_other_skips_unenabled_fatal_and_invalid_key
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB6260 (review R1-1) - the sibling arms of pb6260_f3_when_other_skips_unenabled_io: an
      *> INVALID KEY status (23) and a permanent-error status (35) whose checking is NOT enabled are never offered
      *> to the WHEN phrases of an exception-checking PERFORM, WHEN OTHER included, here with NO USE declarative.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  §2023:14.6.13.1.1 - "if checking for an exception that occurs is not enabled, no exception condition is
      *>    raised": nothing is raised, so no WHEN phrase runs and execution continues after the END-PERFORM.
      *>  §2023:14.9.28.4 GR14 - a WHEN phrase's own exception-name is implicitly enabled for imperative-statement-1
      *>    ("an implicit TURN directive ... is assumed"); WHEN OTHER processes only "those exception conditions
      *>    that are enabled at the point at which they are detected".
      *>  §2023:14.9.28.4 GR17 - a raised condition associated with a WHEN phrase runs that phrase's statement.
      *>
      *>  LEG 1: READ of a missing relative key ends with status 23 (EC-I-O-INVALID-KEY). Only EC-I-O-AT-END is
      *>    enabled (implicitly, by its WHEN), so nothing is raised: "AFTER-1 23".
      *>  LEG 2: OPEN INPUT of a file that does not exist ends with status 35 (EC-I-O-PERMANENT-ERROR). Only
      *>    EC-I-O-INVALID-KEY is enabled (by its WHEN), so nothing is raised: "AFTER-2 35".
      *>  LEG 3 (control): EC-I-O-INVALID-KEY enabled by >>TURN; the leg-1 READ raises it and WHEN OTHER selects
      *>    it: "OTHER-3", then "AFTER-3 23".
      *>  LEG 4 (control): EC-I-O-PERMANENT-ERROR enabled by >>TURN; the leg-2 OPEN raises it and WHEN OTHER
      *>    selects it: "OTHER-4". The condition is FATAL, so after the WHEN statement the run unit ends
      *>    abnormally (§2023:14.6.13.1.3 GR4: "Execution of the last imperative statement is terminated
      *>    abnormally"); "AFTER-4" is never displayed. This leg is last for that reason.
      *>
      *> WHY EACH LEG CAN FAIL: legs 1 and 2 display OTHER-1 / OTHER-2 if the frame is offered a condition that
      *> is not enabled; legs 3 and 4 lose OTHER-3 / OTHER-4 if enabling is ignored by the frame.
      *>
      *> EDITIONS: 2023 only - the exception-checking PERFORM is a 2023 facility; the edition gate is
      *> pb6260-f3-when-other-unenabled-io-below-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6260FIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb6260fik.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS RLF-ST.
           SELECT NF ASSIGN TO "pb6260fik-absent.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS NF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RLF-REC PIC X(4).
       FD NF.
       01 NF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RLF-ST PIC XX.
       01 NF-ST PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       M-SEED.
           OPEN OUTPUT RLF
           MOVE 1 TO RK
           MOVE "AAAA" TO RLF-REC
           WRITE RLF-REC
           CLOSE RLF.
       M-1.
           OPEN INPUT RLF
           MOVE 5 TO RK
           PERFORM
               READ RLF
           WHEN EC-I-O-AT-END FILE RLF
               DISPLAY "AE-1"
           WHEN OTHER
               DISPLAY "OTHER-1"
           END-PERFORM
           DISPLAY "AFTER-1 " RLF-ST
           CLOSE RLF.
       M-2.
           PERFORM
               OPEN INPUT NF
           WHEN EC-I-O-INVALID-KEY FILE NF
               DISPLAY "IK-2"
           WHEN OTHER
               DISPLAY "OTHER-2"
           END-PERFORM
           DISPLAY "AFTER-2 " NF-ST.
       M-3.
           OPEN INPUT RLF
           MOVE 5 TO RK
           >>TURN EC-I-O-INVALID-KEY CHECKING ON
           PERFORM
               READ RLF
           WHEN EC-I-O-AT-END FILE RLF
               DISPLAY "AE-3"
           WHEN OTHER
               DISPLAY "OTHER-3"
           END-PERFORM
           DISPLAY "AFTER-3 " RLF-ST
           CLOSE RLF.
       M-4.
           >>TURN EC-I-O-PERMANENT-ERROR CHECKING ON
           PERFORM
               OPEN INPUT NF
           WHEN EC-I-O-AT-END FILE NF
               DISPLAY "AE-4"
           WHEN OTHER
               DISPLAY "OTHER-4"
           END-PERFORM
           DISPLAY "AFTER-4 " NF-ST
           GOBACK.
END PROGRAM PB6260FIK.
*>--- test
*> id: pb6260_f3_when_other_skips_unenabled_io
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB6260 - an input-output condition whose checking is NOT enabled is never offered to the WHEN
      *> phrases of an exception-checking PERFORM, WHEN OTHER included; it reaches only the USE declaratives.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  §2023:14.6.13.1.1 - "if checking for an exception that occurs is not enabled, no exception condition is
      *>    raised": a condition that is not raised cannot be selected by any WHEN phrase.
      *>  §2023:14.9.28.4 GR14 - "only those exception conditions that are enabled at the point at which they are
      *>    detected are processed by the WHEN OTHER phrase".
      *>  §2023:14.9.28.4 GR17 - an imperative-statement-2 runs when "an exception condition associated with a WHEN
      *>    phrase is raised"; a raised condition's WHEN preempts the USE declarative, so a WHEN that selects
      *>    nothing leaves the USE declarative to run (§2023:14.9.49.4 GR6, status 10 is an unsuccessful completion).
      *>
      *>  LEG A: only EC-I-O-INVALID-KEY is enabled. READ past end of file ends with status 10, which is
      *>    EC-I-O-AT-END (§2023:9.1.13.1); its checking is not enabled, so nothing is raised, no WHEN (WHEN OTHER
      *>    too) runs, and the USE declarative runs: "DECL-F 10".
      *>  LEG B: EC-I-O-AT-END is now enabled. The same READ raises it; WHEN OTHER selects it (it is enabled), the
      *>    USE declarative is ignored (GR17): "OTHER-B".
      *>  LEG C: same, with WHEN EC-I-O-AT-END FILE F: "WHEN-ATEND-C", no USE.
      *>
      *> WHY EACH LEG CAN FAIL: A fails if the frame is offered a non-enabled condition (OTHER-A is displayed and
      *> DECL-F is skipped); B fails if enabling is ignored by the frame (nothing selected, DECL-F displayed); C
      *> fails if a specific WHEN no longer matches an enabled condition.
      *>
      *> EDITIONS: 2023 only - the exception-checking PERFORM is a 2023 facility; the edition gate is
      *> pb6260-f3-when-other-unenabled-io-below-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6260UNEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb6260unen.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-F SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D-F-P.
           DISPLAY "DECL-F " F-ST.
       END DECLARATIVES.
       MAIN SECTION.
       M-SEED.
           OPEN OUTPUT F
           CLOSE F.
       M-A.
           OPEN INPUT F
           >>TURN EC-I-O-INVALID-KEY CHECKING ON
           PERFORM
               READ F
           WHEN EC-I-O-INVALID-KEY FILE F
               DISPLAY "IK-A"
           WHEN OTHER
               DISPLAY "OTHER-A"
           END-PERFORM
           CLOSE F.
       M-B.
           OPEN INPUT F
           >>TURN EC-I-O-AT-END CHECKING ON
           PERFORM
               READ F
           WHEN EC-I-O-INVALID-KEY FILE F
               DISPLAY "IK-B"
           WHEN OTHER
               DISPLAY "OTHER-B"
           END-PERFORM
           CLOSE F.
       M-C.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EC-I-O-AT-END FILE F
               DISPLAY "WHEN-ATEND-C"
           END-PERFORM
           CLOSE F.
           GOBACK.
END PROGRAM PB6260UNEN.
*>--- test
*> id: pb434-finally-transfer-out
*> rules: [GR-14.9.28.4-16]
*> portable: unverified
*>---
      *> kb/Work PB434 - ISO/IEC 1989:2023 14.9.28.4 GR16: "There shall be no statements that include a transfer
      *> of control out of the PERFORM statement within imperative-statement-5". The FINALLY phrase below holds
      *> a GO TO, which used to compile and run IMP1 / FIN / OUTSIDE - "DONE" never printed, the PERFORM was
      *> abandoned from its own end phrase. Each transfer-out statement draws COBOL2927: GO TO, EXIT
      *> PARAGRAPH, EXIT SECTION, GOBACK and NEXT SENTENCE. (Format 3 is a 2023 introduction, so below 2023 the
      *> statement is the edition's COBOL0900 instead - the positive 2023/pb434_finally_exit_perform_admitted
      *> pins the EXIT PERFORM the rule admits.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB434NG.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM
               DISPLAY "IMP1"
           WHEN EC-USER-DEMO
               DISPLAY "WHEN"
           FINALLY
               DISPLAY "FIN"
               GO TO OUTSIDE-PARA
               EXIT PARAGRAPH
               EXIT SECTION
               GOBACK
               IF 1 = 1 NEXT SENTENCE END-IF
           END-PERFORM
           DISPLAY "DONE".
           STOP RUN.
       OUTSIDE-PARA.
           DISPLAY "OUTSIDE".
           STOP RUN.
*>--- test
*> id: pb434_finally_exit_perform_admitted
*> rules: [GR-14.9.28.4-16]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB434 - ISO/IEC 1989:2023 14.9.28.4 GR16 bans a transfer of control OUT of an exception-
      *> checking PERFORM from its FINALLY phrase (imperative-statement-5): "There shall be no statements that
      *> include a transfer of control out of the PERFORM statement within imperative-statement-5"
      *> (negative pb434-finally-transfer-out, COBOL2927). This golden pins what the ban does NOT reach:
      *>   - EXIT PERFORM in imperative-statement-5: GR16 "Any EXIT PERFORM statement within
      *>     imperative-statement-5 transfers control to an implicit CONTINUE statement following the
      *>     END-PERFORM" - so the rest of FINALLY is skipped and the statement after END-PERFORM runs;
      *>   - an inline PERFORM nested in FINALLY whose EXIT PERFORM leaves only that inline PERFORM;
      *>   - an out-of-line PERFORM from FINALLY of a paragraph that itself uses GO TO inside its own range
      *>     (the GO TO is not written within imperative-statement-5, and control returns).
      *> EXPECTED OUTPUT, derived line by line:
      *>   IMP1        imperative-statement-1 runs; no exception, so no WHEN phrase
      *>   LOOP 1      the nested inline PERFORM runs once and EXIT PERFORM leaves it
      *>   SUB 2       PERFORM SUB-P THRU SUB-X: SUB-P's GO TO SUB-X stays in the range, N = 2
      *>   FIN-END     still in FINALLY after both
      *>   DONE        EXIT PERFORM in FINALLY: "FIN-SKIPPED" is never displayed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB434FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               DISPLAY "IMP1"
           WHEN EC-USER-DEMO
               DISPLAY "WHEN"
           FINALLY
               PERFORM UNTIL N > 0
                   ADD 1 TO N
                   DISPLAY "LOOP " N
                   EXIT PERFORM
               END-PERFORM
               PERFORM SUB-P THRU SUB-X
               DISPLAY "SUB " N
               DISPLAY "FIN-END"
               EXIT PERFORM
               DISPLAY "FIN-SKIPPED"
           END-PERFORM
           DISPLAY "DONE"
           GOBACK.
       SUB-P.
           ADD 1 TO N
           GO TO SUB-X.
       SUB-Y.
           ADD 5 TO N.
       SUB-X.
           EXIT.
END PROGRAM PB434FA.
*>--- test
*> id: pb438-f3-when-other-below-2023
*> rules: [GR-14.9.28.4-18]
*> portable: unverified
*>---
      *> kb/Work PB438 - the negative half of
      *> conformance:cases/14.9.28-PERFORM/pb438_f3_when_other_nonfatal_resumes_in_place. WHEN OTHER belongs to the
      *> exception-checking (Format 3) PERFORM, a COBOL-2023 introduction (Annex E.3.3 item 36), so below 2023 the
      *> statement is refused (COBOL0900) and nothing is dropped silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB438OTHN.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EC-USER-DEMO
               CONTINUE
           WHEN OTHER
               CONTINUE
           END-PERFORM.
           STOP RUN.
*>--- test
*> id: pb438_f3_when_other_nonfatal_resumes_in_place
*> rules: [GR-14.9.28.4-18, GR-14.9.28.4-19, GR-14.9.28.4-20]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB438 - where control goes after WHEN OTHER's imperative-statement-3 (docs/CONFORMANCE.md §3,
      *> "where control goes after WHEN OTHER's imperative-statement-3").
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.28.4 GR18 - "If during the execution of imperative-statement-1 any exception condition that is not
      *>   associated with any exception condition specified in a WHEN phrase is raised and there is a WHEN OTHER
      *>   phrase, imperative-statement-3 is executed." It then prints TWO consecutive sentences naming different
      *>   destinations: "control is passed to the end of the PERFORM statement or, if WHEN COMMON is specified, to
      *>   imperative-statement-4", and "control is passed as indicated in General rule 14.9.29 or, if WHEN COMMON
      *>   is specified, to imperative-statement-4" (a clause number where a general-rule number belongs).
      *>  14.9.28.4 GR20 - "If an exception-condition was raised during the processing of imperative-statement-1 that
      *>   caused a transfer to the imperative-statement in a WHEN phrase, and the processing in General rules 17, 18,
      *>   and 19 is completed, return depends on whether the exception condition was fatal or nonfatal. If the
      *>   exception condition was nonfatal, execution continues with an implicit CONTINUE statement immediately
      *>   following the statement in imperative-statement-1 in which the exception condition occurred."
      *>  GR20 names General rule 18, so the destination after imperative-statement-3 is GR20's: the second sentence,
      *>  with its misprinted reference read as General rule 20, exactly as GR17 and GR19 word it. A nonfatal
      *>  condition therefore resumes IN PLACE and the rest of imperative-statement-1 still runs - with or without a
      *>  WHEN COMMON (GR19: imperative-statement-4 completes "as indicated in General rule 20").
      *>
      *> THE PROBE has NO RESUME in either WHEN OTHER: a RESUME NEXT STATEMENT there would print the same lines under
      *> both sentences and so tell them apart not at all. EC-USER-DEMO is a user-defined (nonfatal) exception-name
      *> that no WHEN names, EC-ALL checking is on (GR14: WHEN OTHER processes only conditions enabled where they are
      *> detected), and each RAISE is followed by a DISPLAY that only the resume-in-place reading reaches.
      *>
      *> EXPECTED (GR18 + GR20, then GR18 + GR19 + GR20):
      *>   OTHER-1 AFTER-1 DONE-1       (imp-3, then the statement after the RAISE, then the end of the PERFORM)
      *>   OTHER-2 COMMON-2 AFTER-2     (imp-3, imp-4 per GR18/GR19, then GR20's resume)
      *>   DONE-2
      *> The exception-checking PERFORM is new in COBOL-2023 (Annex E.3.3 item 36), so 2023 is the whole edition window.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB438OTH.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               RAISE EXCEPTION EC-USER-DEMO
               DISPLAY "AFTER-1"
           WHEN EC-BOUND-SUBSCRIPT
               DISPLAY "SPECIFIC-1"
           WHEN OTHER
               DISPLAY "OTHER-1"
           END-PERFORM.
           DISPLAY "DONE-1".
           PERFORM
               RAISE EXCEPTION EC-USER-DEMO
               DISPLAY "AFTER-2"
           WHEN EC-BOUND-SUBSCRIPT
               DISPLAY "SPECIFIC-2"
           WHEN OTHER
               DISPLAY "OTHER-2"
           WHEN COMMON
               DISPLAY "COMMON-2"
           END-PERFORM.
           DISPLAY "DONE-2".
           GOBACK.
END PROGRAM PB438OTH.
*>--- test
*> id: ec_range_perform_varying
*> rules: [GR-14.9.28.4-3]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> EC-RANGE-PERFORM-VARYING (ISO §2023:14.9.28.4 GR3, spec :29222; Table 13 Fatal): when a PERFORM VARYING/AFTER
      *> initializes an INDEX-NAME from an IDENTIFIER FROM operand whose value is NOT POSITIVE (<= 0). NARROW — only
      *> an index-name target with an IDENTIFIER (not literal, not index-name) FROM; a data-item induction variable
      *> and a literal FROM are out of GR3 scope. Under >>TURN … CHECKING ON the USE declarative catches the fatal EC
      *> and RESUME AT NEXT STATEMENT continues (§2023:14.9.33). The FROM value is tested (GR3 — the item, not the index).
      *>
      *> ⛔ "IDENTIFIER" IS EVERY §2023:8.4.3.1.2 IDENTIFIER FORMAT, NOT ONE OF THEM (kb/Work PB439). P7 is the leg that
      *> says so: a FUNCTION-IDENTIFIER FROM operand — §2023:8.4.3.2.4 GR1, "a function-identifier references a temporary
      *> data item whose value is determined when the function is referenced at runtime" — is an identifier, so GR3
      *> governs it. It used to take the unchecked path (the guard tested the bound node's C# type), so the FATAL EC
      *> was never set to exist and the index was left holding occurrence 0.
      >>TURN EC-RANGE-PERFORM-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-RNG-PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       01 WS-U.
          05 WS-F PIC 9 OCCURS 5 TIMES INDEXED BY JX.
       01 WS-ZERO PIC S9 VALUE 0.
       01 WS-NEG  PIC S9 VALUE -1.
       01 WS-POS  PIC S9 VALUE 1.
       01 WS-DVAR PIC S9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-PERFORM-VARYING.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> positive control: index-name FROM data item = 1 -> no raise.
           DISPLAY "P1-POS".
           PERFORM VARYING IX FROM WS-POS BY 1 UNTIL IX > 3 CONTINUE END-PERFORM.
           DISPLAY "P1-DONE".
      *> RAISE: index-name FROM data item = 0 -> fatal, caught, RESUME.
           DISPLAY "P2-ZERO".
           PERFORM VARYING IX FROM WS-ZERO BY 1 UNTIL IX > 3 CONTINUE END-PERFORM.
           DISPLAY "P2-AFTER".
      *> RAISE: index-name FROM data item = -1 -> fatal, caught, RESUME.
           DISPLAY "P3-NEG".
           PERFORM VARYING IX FROM WS-NEG BY 1 UNTIL IX > 3 CONTINUE END-PERFORM.
           DISPLAY "P3-AFTER".
      *> control: a LITERAL FROM is out of GR3 scope (GR3's premise is "an identifier is specified in the
      *> associated FROM phrase"), so no raise. ⛔ THE LITERAL IS 1, NOT 0, AND IT HAS TO BE (kb/Work PB432):
      *> §2023:14.9.28.3 SR4b says "The literal in the associated FROM phrase shall be a positive integer" whenever an
      *> index-name is varied, so `FROM 0` here is not conforming source at all — this leg used to write it and
      *> assert it compiled clean, which is the SR4 b) hole itself. GR3's exclusion of literals is therefore
      *> unobservable in conforming source when the target is an index-name; what P4 pins is that the literal arm
      *> emits no check, and pb432-varying-operand-rules is the negative that pins SR4 b).
           DISPLAY "P4-LIT".
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 3 CONTINUE END-PERFORM.
           DISPLAY "P4-DONE".
      *> control: data-item induction variable FROM 0 (not an index-name) -> out of GR3 scope, no raise.
           DISPLAY "P5-DVAR".
           PERFORM VARYING WS-DVAR FROM WS-ZERO BY 1 UNTIL WS-DVAR > 3 CONTINUE END-PERFORM.
           DISPLAY "P5-DONE".
      *> RAISE: AFTER-level index-name FROM data item = 0 -> fatal, caught, RESUME.
           DISPLAY "P6-AFTERLVL".
           PERFORM VARYING IX FROM WS-POS BY 1 UNTIL IX > 1
                   AFTER JX FROM WS-ZERO BY 1 UNTIL JX > 1
               CONTINUE
           END-PERFORM.
           DISPLAY "P6-AFTER".
      *> RAISE: index-name FROM a FUNCTION-IDENTIFIER whose result is 0 -> fatal, caught, RESUME (kb/Work PB439).
           DISPLAY "P7-FN".
           PERFORM VARYING IX FROM FUNCTION INTEGER(WS-ZERO) BY 1 UNTIL IX > 3
               CONTINUE
           END-PERFORM.
           DISPLAY "P7-AFTER".
      *> control: index-name FROM a FUNCTION-IDENTIFIER whose result is POSITIVE -> no raise (the guard is
      *> emitted for every identifier form, and it tests the VALUE).
           DISPLAY "P8-FNPOS".
           PERFORM VARYING IX FROM FUNCTION INTEGER(WS-POS) BY 1 UNTIL IX > 3
               CONTINUE
           END-PERFORM.
           DISPLAY "P8-DONE".
           GOBACK.
END PROGRAM EC-RNG-PV.
*>--- test
*> id: pb440_perform_test_after_empty
*> rules: [GR-14.9.28.4-4, GR-14.9.28.4-13]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB440 - PERFORM ... WITH TEST AFTER VARYING ... AFTER ... over an EMPTY procedure range
      *> (ISO 14.9.28.4 GR13 c) 1-4), beside its INLINE twin and beside the same phrase over a NON-EMPTY range.
      *> Before the fix the out-of-line form over an empty section was a no-op: GR13 a) never ran and no
      *> condition of any level was ever evaluated, so A and B kept their VALUE 7.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> GR13 a) - "All induction variables are set to their associated initialization values in the left-to-right
      *>   order in which the induction variables are specified" => A=1, B=1 before anything else. This happens
      *>   whether or not the specified set is empty, because GR5's transfer of control is what an empty set
      *>   lacks, not GR13 a)'s initialization.
      *> GR13 c) - with TEST AFTER and one AFTER phrase:
      *>     1. the specified set is executed;
      *>     2. the rightmost condition-2 (B > 3) is evaluated;
      *>     3. if it is false, B is incremented and execution resumes at the body;
      *>     4. if it is true, the condition to its left (A > 3) is evaluated. While THAT is false, A is
      *>        incremented, every induction variable to the right of it is set to its initialization value
      *>        (B := 1), and execution resumes at the body. When no condition is found to be false, control is
      *>        transferred to the end of the PERFORM statement.
      *>   (The "execution proceeds with step 13 a" cross-references in c) 3 and c) 4 are the standard's own
      *>   unedited internal references - taken literally they would re-initialize every induction variable and
      *>   never terminate - so the operational target is step c) 1. That reading is adjudicated in kb/Work
      *>   PB436 4, against the canonical PDF.)
      *>   Body-first therefore gives each level ONE more pass than TEST BEFORE would: A takes 1,2,3,4 and for
      *>   each of them B takes 1,2,3,4, so the body runs 4 x 4 = 16 times and the statement ends with the values
      *>   the last body execution saw (NOTE 6): A=4, B=4.
      *> GR4  - "An inline PERFORM statement and an out-of-line PERFORM statement function identically", so the
      *>   INLINE twin gives C=4, D=4 and a count of 16.
      *> GR5  - an EMPTY specified set has no first statement to transfer to, so the out-of-line empty form runs
      *>   the same 16-iteration scaffold over a body that does nothing: N stays 0 and TAIL-SEC never runs.
      *>
      *>   EMPTY    A=4 B=4 N=0000
      *>   INLINE   C=4 D=4 M=0016
      *>   NONEMPTY A=4 B=4 K=0016
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440AFTEREMPTY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 7.
       01 C PIC 9 VALUE 7.
       01 D PIC 9 VALUE 7.
       01 N PIC 9(4) VALUE 0.
       01 M PIC 9(4) VALUE 0.
       01 K PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           PERFORM EMPTY-SEC WITH TEST AFTER
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           DISPLAY "EMPTY    A=" A " B=" B " N=" N
           PERFORM WITH TEST AFTER
                   VARYING C FROM 1 BY 1 UNTIL C > 3
                     AFTER D FROM 1 BY 1 UNTIL D > 3
               ADD 1 TO M
           END-PERFORM
           DISPLAY "INLINE   C=" C " D=" D " M=" M
           MOVE 7 TO A
           MOVE 7 TO B
           PERFORM COUNT-P WITH TEST AFTER
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           DISPLAY "NONEMPTY A=" A " B=" B " K=" K
           GOBACK.
       COUNT-P.
           ADD 1 TO K.
       EMPTY-SEC SECTION.
       TAIL-SEC SECTION.
       TAIL-P.
           ADD 1 TO N.
END PROGRAM PB440AFTEREMPTY.
