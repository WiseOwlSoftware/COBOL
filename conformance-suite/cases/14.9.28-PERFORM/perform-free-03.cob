*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb440_perform_empty_range_2023
*> rules: [GR-14.9.28.4-4, GR-14.9.28.4-5, GR-14.9.28.4-6, GR-14.9.28.4-8, GR-14.9.28.4-9, GR-14.9.28.4-13]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB440 - PERFORM of an EMPTY procedure range. A section with ZERO paragraphs is legal:
      *> ISO 14.4.2 - "A section consists of a section header followed by zero, one, or more successive
      *> paragraphs". It makes 14.9.28.4 GR4's SPECIFIED SET OF STATEMENTS empty, and an empty set is a set.
      *>
      *> Two arms of one root cause were wrong and each is measured below.
      *>   ARM A - the binder returned a no-op for `start > end`, DELETING the whole control phrase with the
      *>           body, so GR13 a) never ran: the induction variables kept whatever a preceding MOVE left
      *>           in them and no condition of any level was ever evaluated.
      *>   ARM B - with THRU written that test was skipped and the dispatcher was handed the inverted pair
      *>           (start, start-1). Its return test (`__atExit && __pc == __exitPc + 1`) can never fire on
      *>           such a pair, so it ran from the range start to the END OF THE PC SPACE - the FOLLOWING
      *>           sections' statements, once per iteration of the control phrase.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> 14.9.28.4 GR4 - "An inline PERFORM statement and an out-of-line PERFORM statement function
      *>   identically according to the following rules." The first two lines are the SAME control phrase
      *>   written both ways over the same (empty) body, so they shall agree digit for digit.
      *> 14.9.28.4 GR13 a) - "All induction variables are set to their associated initialization values in
      *>   the left-to-right order in which the induction variables are specified" => A=1, B=1 BEFORE any
      *>   transfer of control. VALUE 7 is therefore erased whatever the body does.
      *> 14.9.28.4 GR13 e) - condition-1 (A > 3) is evaluated first; while it is false the AFTER condition
      *>   (B > 3) is the current one, and each time IT goes true its induction variable is RESET to its
      *>   initialization value and the variable to its left is augmented. So B walks 1,2,3 then resets to 1
      *>   while A becomes 2 ... and the statement ends when A reaches 4 with B just reset:
      *>       A=4 B=1, and identically C=4 D=1.
      *> 14.9.28.4 GR5 - "control is transferred to the first statement of the specified set of statements":
      *>   an EMPTY set has no first statement, so NO transfer takes place and TAIL-SEC never runs. Every
      *>   N below is therefore 0 - PLAIN (GR8, the set executed once), THRUBASIC (GR8 over the empty THRU
      *>   composition), THRUTIMES (GR9, three iterations of nothing), THRUVAR (GR13 over the same set).
      *>   Before the fix these read N=1, N=3 and nine executions of TAIL-SEC respectively.
      *> 14.9.28.4 GR10 - "If the condition is true when the PERFORM statement is entered, and the TEST
      *>   BEFORE phrase is specified or implied, no transfer to the specified set of statements takes
      *>   place": ZEROTRIP's condition N = 0 holds on entry, so the statement is a zero-trip loop => N=0.
      *> ⛔ THE INLINE TWIN'S BODY IS `CONTINUE`, AND THAT IS THE RULE, NOT A CONCESSION (kb/Work PB396).
      *> 14.9.28.2 Format 2 prints `PERFORM [ times|until|varying ] imperative-statement-1 END-PERFORM`
      *> with imperative-statement-1 UNBRACKETED, and 5.2.6.2 gives the omission licence to BRACKETED
      *> portions only — so the standard offers NO inline spelling of an empty imperative-statement-1.
      *> The EMPTY procedure RANGE this program is about is an out-of-line fact (14.4.2 lets a section
      *> consist of zero paragraphs); its GR4 inline twin is a body that DOES NOTHING, which 14.9.9 spells
      *> CONTINUE — "a no operation" — so the loop's induction-variable behaviour, and this program's
      *> expected output, are unchanged. Written empty, the statement parsed only because the grammar
      *> said `statementBlock*`; it is now COBOL2072.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440EMPTY23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 7.
       01 C PIC 9 VALUE 7.
       01 D PIC 9 VALUE 7.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           PERFORM EMPTY-SEC
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
                     AFTER D FROM 1 BY 1 UNTIL D > 3
               CONTINUE
           END-PERFORM
           DISPLAY "OUTOFLINE A=" A " B=" B
           DISPLAY "INLINE    C=" C " D=" D
           MOVE 0 TO N
           PERFORM EMPTY-SEC
           DISPLAY "PLAIN N=" N
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC
           DISPLAY "THRUBASIC N=" N
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC 3 TIMES
           DISPLAY "THRUTIMES N=" N
           MOVE 0 TO N
           MOVE 7 TO A
           MOVE 7 TO B
           PERFORM EMPTY-SEC THRU EMPTY-SEC
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           DISPLAY "THRUVAR A=" A " B=" B " N=" N
           MOVE 0 TO N
           PERFORM EMPTY-SEC UNTIL N = 0
           DISPLAY "ZEROTRIP N=" N
           GOBACK.
       EMPTY-SEC SECTION.
       TAIL-SEC SECTION.
       TAIL-P.
           ADD 1 TO N.
END PROGRAM PB440EMPTY23.
*>--- test
*> id: pb440_perform_empty_range_2002
*> rules: [GR-14.9.28.4-4, GR-14.9.28.4-8, GR-14.9.28.4-9, GR-14.9.28.4-13]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB440 - PERFORM of an EMPTY procedure range, at --std 2002. The full derivation and both
      *> measured arms are in conformance-suite/cases/14.9.28-PERFORM/pb440_perform_empty_range_2023.cob; this is the 2002
      *> WITNESS, because the rule is edition-INDEPENDENT and the defect had no edition arm.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.4.2  - "A section consists of a section header followed by zero, one, or more successive
      *>            paragraphs", so EMPTY-SEC is legal and 14.9.28.4 GR4's specified set is empty.
      *> GR4     - "An inline PERFORM statement and an out-of-line PERFORM statement function identically":
      *>            the two VARYING phrases below are the same phrase written both ways => same answer.
      *> GR13 a) - all induction variables are set to their initialization values BEFORE any transfer, so
      *>            VALUE 7 is erased: A=1,B=1 at entry.
      *> GR13 e) - B walks 1,2,3 and resets to 1 as A is augmented; the statement ends with A=4, B=1.
      *> GR5     - an empty set has no first statement, so no transfer takes place and TAIL-SEC never runs;
      *>            GR8 (the set executed once) and GR9 (three times) both leave N=0.
      *> ⛔ THE INLINE TWIN'S BODY IS `CONTINUE`, AND THAT IS THE RULE, NOT A CONCESSION (kb/Work PB396).
      *> 14.9.28.2 Format 2 prints `PERFORM [ times|until|varying ] imperative-statement-1 END-PERFORM`
      *> with imperative-statement-1 UNBRACKETED, and 5.2.6.2 gives the omission licence to BRACKETED
      *> portions only — so the standard offers NO inline spelling of an empty imperative-statement-1.
      *> The EMPTY procedure RANGE this program is about is an out-of-line fact (14.4.2 lets a section
      *> consist of zero paragraphs); its GR4 inline twin is a body that DOES NOTHING, which 14.9.9 spells
      *> CONTINUE — "a no operation" — so the loop's induction-variable behaviour, and this program's
      *> expected output, are unchanged. Written empty, the statement parsed only because the grammar
      *> said `statementBlock*`; it is now COBOL2072.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440EMPTY02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 7.
       01 C PIC 9 VALUE 7.
       01 D PIC 9 VALUE 7.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           PERFORM EMPTY-SEC
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
                     AFTER D FROM 1 BY 1 UNTIL D > 3
               CONTINUE
           END-PERFORM
           DISPLAY "OUTOFLINE A=" A " B=" B
           DISPLAY "INLINE    C=" C " D=" D
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC
           DISPLAY "THRUBASIC N=" N
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC 3 TIMES
           DISPLAY "THRUTIMES N=" N
           GOBACK.
       EMPTY-SEC SECTION.
       TAIL-SEC SECTION.
       TAIL-P.
           ADD 1 TO N.
END PROGRAM PB440EMPTY02.
*>--- test
*> id: pb440_perform_empty_range_2014
*> rules: [GR-14.9.28.4-4, GR-14.9.28.4-8, GR-14.9.28.4-9, GR-14.9.28.4-13]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB440 - PERFORM of an EMPTY procedure range, at --std 2014. The full derivation and both
      *> measured arms are in conformance-suite/cases/14.9.28-PERFORM/pb440_perform_empty_range_2023.cob; this is the 2014
      *> WITNESS, because the rule is edition-INDEPENDENT and the defect had no edition arm.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.4.2  - "A section consists of a section header followed by zero, one, or more successive
      *>            paragraphs", so EMPTY-SEC is legal and 14.9.28.4 GR4's specified set is empty.
      *> GR4     - "An inline PERFORM statement and an out-of-line PERFORM statement function identically":
      *>            the two VARYING phrases below are the same phrase written both ways => same answer.
      *> GR13 a) - all induction variables are set to their initialization values BEFORE any transfer, so
      *>            VALUE 7 is erased: A=1,B=1 at entry.
      *> GR13 e) - B walks 1,2,3 and resets to 1 as A is augmented; the statement ends with A=4, B=1.
      *> GR5     - an empty set has no first statement, so no transfer takes place and TAIL-SEC never runs;
      *>            GR8 (the set executed once) and GR9 (three times) both leave N=0.
      *> ⛔ THE INLINE TWIN'S BODY IS `CONTINUE`, AND THAT IS THE RULE, NOT A CONCESSION (kb/Work PB396).
      *> 14.9.28.2 Format 2 prints `PERFORM [ times|until|varying ] imperative-statement-1 END-PERFORM`
      *> with imperative-statement-1 UNBRACKETED, and 5.2.6.2 gives the omission licence to BRACKETED
      *> portions only — so the standard offers NO inline spelling of an empty imperative-statement-1.
      *> The EMPTY procedure RANGE this program is about is an out-of-line fact (14.4.2 lets a section
      *> consist of zero paragraphs); its GR4 inline twin is a body that DOES NOTHING, which 14.9.9 spells
      *> CONTINUE — "a no operation" — so the loop's induction-variable behaviour, and this program's
      *> expected output, are unchanged. Written empty, the statement parsed only because the grammar
      *> said `statementBlock*`; it is now COBOL2072.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440EMPTY14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 7.
       01 C PIC 9 VALUE 7.
       01 D PIC 9 VALUE 7.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           PERFORM EMPTY-SEC
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
                     AFTER D FROM 1 BY 1 UNTIL D > 3
               CONTINUE
           END-PERFORM
           DISPLAY "OUTOFLINE A=" A " B=" B
           DISPLAY "INLINE    C=" C " D=" D
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC
           DISPLAY "THRUBASIC N=" N
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC 3 TIMES
           DISPLAY "THRUTIMES N=" N
           GOBACK.
       EMPTY-SEC SECTION.
       TAIL-SEC SECTION.
       TAIL-P.
           ADD 1 TO N.
END PROGRAM PB440EMPTY14.
*>--- test
*> id: pb433-perform-range-straddles-declaratives
*> rules: [SR-14.9.28.3-11]
*> portable: unverified
*>---
      *> ISO §2023:14.9.28.3 SR11: "When procedure-name-1 and procedure-name-2 are both specified and either is the
      *> name of a procedure in the declaratives portion of the procedure division, both shall be
      *> procedure-names in the same declarative section." The rule is X3.23-1985's and is carried unchanged
      *> through 2002/2014/2023, so there is no edition below it and every --std rejects.
      *>
      *> HALF 1 of the rule (kb/Work PB433) — procedure-name-1 is a procedure of declarative section D-SEC and
      *> procedure-name-2 is in the NONdeclarative portion. Accepted, this compiled clean at every --std and
      *> then died: the specified set (§2023:14.9.28.4 GR4) runs forward from the declarative paragraph through
      *> whatever physically follows END DECLARATIVES, which includes MAIN-P and therefore the PERFORM itself,
      *> so the dispatcher recursed until the CLR killed the process with a stack overflow.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB433STRADDLE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb433-straddle.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-P1.
           ADD 1 TO N.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           PERFORM D-P1 THRU MAIN-P2
           DISPLAY "N=" N
           STOP RUN.
       MAIN-P2.
           ADD 10 TO N.
*>--- test
*> id: pb433-perform-range-two-declarative-sections
*> rules: [SR-14.9.28.3-11]
*> portable: unverified
*>---
      *> ISO §2023:14.9.28.3 SR11: "When procedure-name-1 and procedure-name-2 are both specified and either is the
      *> name of a procedure in the declaratives portion of the procedure division, both shall be
      *> procedure-names in the same declarative section." Unchanged since X3.23-1985, so every --std rejects.
      *>
      *> HALF 2 of the rule (kb/Work PB433) — the QUIET half, and the one a "reject when one end is declarative
      *> and the other is not" screen would leave open: BOTH names are in the declaratives portion, but in two
      *> DIFFERENT declarative sections. Accepted, this ran and printed N=0011, silently executing a range that
      *> spans two USE procedures with different dispatch conditions (D-SEC1 is the error procedure for F1,
      *> D-SEC2 for F2). The witness for that half is here, beside the loud one, because one predicate decides
      *> both: the two ends shall be procedures of the SAME declarative section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB433TWODECLSECS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb433-two-1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb433-two-2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       FD F2.
       01 F2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-P1.
           ADD 1 TO N.
       D-SEC2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D-P2.
           ADD 10 TO N.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           PERFORM D-P1 THRU D-P2
           DISPLAY "N=" N
           STOP RUN.
*>--- test
*> id: pb6488-s2-perform-range-2002
*> rules: [SR-14.9.28.3-11]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb433-perform-range-straddles-declaratives, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO §2023:14.9.28.3 SR11: "When procedure-name-1 and procedure-name-2 are both specified and either is the
      *> name of a procedure in the declaratives portion of the procedure division, both shall be
      *> procedure-names in the same declarative section." The rule is X3.23-1985's and is carried unchanged
      *> through 2002/2014/2023, so there is no edition below it and every --std rejects.
      *>
      *> HALF 1 of the rule (kb/Work PB433) — procedure-name-1 is a procedure of declarative section D-SEC and
      *> procedure-name-2 is in the NONdeclarative portion. Accepted, this compiled clean at every --std and
      *> then died: the specified set (§2023:14.9.28.4 GR4) runs forward from the declarative paragraph through
      *> whatever physically follows END DECLARATIVES, which includes MAIN-P and therefore the PERFORM itself,
      *> so the dispatcher recursed until the CLR killed the process with a stack overflow.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2PERFORMRANGE2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb433-straddle.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-P1.
           ADD 1 TO N.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           PERFORM D-P1 THRU MAIN-P2
           DISPLAY "N=" N
           STOP RUN.
       MAIN-P2.
           ADD 10 TO N.
*>--- test
*> id: pb390-perform-unknown-procedure-name-1
*> rules: [SR-14.9.28.3-12]
*> portable: unverified
*>---
*> kb/Work PB390 - ISO 14.9.28.3 SR12: "Procedure-name-1 shall be the name of either a paragraph or a
*> section in the same source element as that in which the PERFORM statement is specified." NO-SUCH-PARA
*> is neither, so the reference identifies no resource (8.4.2.1) and 4.2.2 paragraph 2 puts the verdict in
*> the COMPILE-TIME mechanism. Before PB390 the binder DECIDED this rule correctly and then returned
*> BoundUnsupported: the program compiled, an assembly was produced, and the run unit aborted with
*> NotImplementedCobolFeatureException - telling the programmer WiseOwl COBOL was incomplete when the SOURCE
*> is wrong. The statement sits on a path the flow reaches, but the diagnostic must not depend on that.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB390PERFSR12.
PROCEDURE DIVISION.
MAIN.
    PERFORM NO-SUCH-PARA.
    STOP RUN.
P1.
    DISPLAY "P1".
*>--- test
*> id: pb390-perform-unknown-procedure-name-2
*> rules: [SR-14.9.28.3-13]
*> portable: unverified
*>---
*> kb/Work PB390 - ISO 14.9.28.3 SR13, the procedure-name-2 twin of SR12: "Procedure-name-2 shall be the
*> name of either a paragraph or a section in the same source element as that in which the PERFORM
*> statement is specified." Two rules, two if blocks, ONE shape - the two-arm defect this project keeps
*> finding, so the THRU arm gets its own case. Note what must NOT be rejected with it: an INVERTED range
*> (procedure-name-2 physically preceding procedure-name-1) is legal, 14.9.28.4 GR6, and the positive
*> golden conformance-suite/cases/8.4.4-Condition-name/pb390_procedure_and_condition_operands.cob keeps the THRU composition green.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB390PERFSR13.
PROCEDURE DIVISION.
MAIN.
    PERFORM P1 THRU NO-SUCH-PARA.
    STOP RUN.
P1.
    DISPLAY "P1".
P2.
    DISPLAY "P2".
*>--- test
*> id: pb4831-perform-varying-parenthesized-length-of-variable-length-group
*> rules: [SR-14.9.28.3-2]
*> portable: unverified
*>---
      *> PB4831 - the parenthesized twin of pb4831_perform_varying_length_of_variable_length_group. ISO §2023:14.9.28.2's FROM phrase
      *> prints { identifier-3 | index-name-2 | literal-1 }; "(FUNCTION LENGTH (VG))" is "an arithmetic expression enclosed in
      *> parentheses" (§2023:8.8.1.1), no identifier, so it is refused although the bare function is admitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPVPARENVGLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K     PIC 9 VALUE 3.
       01 VG.
          05 T  PIC X OCCURS 1 TO 9 DEPENDING ON K.
       01 I     PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM (FUNCTION LENGTH (VG)) BY 1 UNTIL I > 5
               DISPLAY I
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb4831_perform_varying_length_of_variable_length_group
*> rules: [SR-14.9.28.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB4831 - PERFORM VARYING's FROM and BY take a function-identifier. ISO §2023:14.9.28.3 SR2 asks of each identifier a numeric
      *> item, and FUNCTION LENGTH (VG) is a function-identifier (§2023:8.4.3.1.2 Format 1) whose value is the integer 3 while VG's
      *> OCCURS DEPENDING ON item holds 3 (§2023:15.50.4 RV4b). It is an identifier in the FROM and BY phrases and the
      *> integer SR4 a) / SR5 b) ask of an identifier beside an index-name, so each loop below runs: I counts 3, 4, 5 from the
      *> function in FROM; J counts 1, 4, 7 by the function in BY; after MOVE 4 TO K the index-name loop starts at occurrence 4 (the function's value then) and ends after it.
      *> The bare function was refused COBOL2119 as "an arithmetic expression" because its BoundBinary sum was read by tree shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4831ACCEPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K     PIC 9 VALUE 3.
       01 VG.
          05 T  PIC X OCCURS 1 TO 9 DEPENDING ON K INDEXED BY IX.
       01 I     PIC 99.
       01 J     PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM FUNCTION LENGTH (VG) BY 1 UNTIL I > 5
               DISPLAY "I " I
           END-PERFORM
           PERFORM VARYING J FROM 1 BY FUNCTION LENGTH (VG) UNTIL J > 9
               DISPLAY "J " J
           END-PERFORM
           MOVE 4 TO K
           PERFORM VARYING IX FROM FUNCTION LENGTH (VG) BY 1 UNTIL IX > 4
               SET I TO IX
               DISPLAY "IX " I
           END-PERFORM
           GOBACK.
END PROGRAM PB4831ACCEPT.
*>--- test
*> id: pb86-perform-times-non-integer-function
*> rules: [SR-14.9.28.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.28.3 SR2: "Identifier-1 shall be an integer." A function-identifier is an identifier
      *> (8.4.3.2.4 GR1) whose temporary item has the function's type (15.2): SQRT is type numeric, not
      *> integer (15.83), so it is not an integer count. kb/Work PB86: the FUNCTION spelling was a parse
      *> error and the keyword-omitted spelling ran the body once; now both bind, and both are screened here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB86NEGFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           PERFORM COUNT-IT FUNCTION SQRT(2) TIMES.
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
*>--- test
*> id: pb86_perform_times_function_count
*> rules: [SR-14.9.28.3-2, GR-14.9.28.4-7, GR-15.2-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB86. §2023:14.9.28.2 Format 2: `PERFORM proc {identifier-1 |
      *> integer-1} TIMES`; §2023:8.4.3.2.4 GR1 makes a function-identifier an
      *> identifier referencing a temporary item, and §2023:14.9.28.3 SR2 asks only
      *> that identifier-1 be an integer — met by an integer-type function
      *> (§2023:15.2 type 5). The keyword-omitted spelling (§2023:8.4.3.2.3 SR2, FUNCTION ALL
      *> INTRINSIC) bound and ran the body ONCE (the emitter's `_ => "1"`
      *> default); the FUNCTION spelling was a parse error. GR7: the count is
      *> determined once. Expected counts are the functions' §15 values:
      *> INTEGER(3.7) = 3 (§2023:15.44 — the greatest integer ≤ 3.7),
      *> INTEGER-PART(2.9) = 2 (§2023:15.49), LENGTH("ABCD") = 4 (§2023:15.50),
      *> MOD(7, 3) = 1 (§2023:15.64), and the identifier/literal controls. A
      *> trailing-P item (PIC 9P VALUE 20) IS an integer (no digit position right
      *> of the decimal point) and counts by VALUE, 20 — not by its stored digit;
      *> a GO TO … DEPENDING ON selector reads the same way (§2023:14.9.17 — value 10
      *> is out of range for two procedure-names, so control falls through).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB86TIMES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT     PIC 99 VALUE 0.
       01 N3      PIC 9 VALUE 3.
       01 NP      PIC 9P VALUE 20.
       01 NB      PIC 9(4) COMP-5 VALUE 4.
       01 SEL     PIC 9P VALUE 10.
       PROCEDURE DIVISION.
           PERFORM COUNT-IT INTEGER(3.7) TIMES.
           DISPLAY "T1 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM COUNT-IT FUNCTION INTEGER-PART(2.9) TIMES.
           DISPLAY "T2 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM COUNT-IT LENGTH("ABCD") TIMES.
           DISPLAY "T3 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM COUNT-IT THRU COUNT-IT-X FUNCTION MOD(7, 3) TIMES.
           DISPLAY "T4 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM INTEGER(2.5) TIMES
              ADD 1 TO CNT
           END-PERFORM.
           DISPLAY "T5 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM COUNT-IT N3 TIMES.
           DISPLAY "T6 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM COUNT-IT NP TIMES.
           DISPLAY "T7 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM COUNT-IT NB TIMES.
           DISPLAY "T8 CNT=" CNT.
           MOVE 0 TO CNT.
           PERFORM COUNT-IT 2 TIMES.
           DISPLAY "T9 CNT=" CNT.
           GO TO L1 L2 DEPENDING ON SEL.
           DISPLAY "T10 FELL THROUGH".
           GOBACK.
       L1.
           DISPLAY "T10 L1".
           GOBACK.
       L2.
           DISPLAY "T10 L2".
           GOBACK.
       COUNT-IT.
           ADD 1 TO CNT.
       COUNT-IT-X.
           CONTINUE.
END PROGRAM PB86TIMES.
