      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4224-literal-after-a-condition
      *> rules: [FMT-14.9.19.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4224, review R1-1 - a literal written directly
      *> after the condition of an IF, where THEN or a statement may
      *> begin but a literal does not. ISO 14.5.3.1 "A procedure
      *> division statement begins with the first word of the
      *> statement name" (cite.py --check 14.5.3.1 -> OK). The
      *> condition could also be lengthened (AND, OR, an operator),
      *> which the parser has left behind once the condition is
      *> complete, so the sentence lists no expected words: a list
      *> of the statements alone would claim the operators are
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4224C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF W-N = 1 5 CONTINUE END-IF.
           STOP RUN.
      *>--- test
      *> id: pb4224-literal-where-a-statement-begins
      *> rules: [FMT-14.9.19.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4224 - a literal written where a statement must begin
      *> is named by the diagnostic, not left the bare COBOL0001. ISO
      *> 14.5.3.1 "A procedure division statement begins with the first
      *> word of the statement name" (cite.py --check 14.5.3.1 -> OK)
      *> and 14.5.1 "Statement names are identified in Table 12,
      *> Procedural statements" (cite.py --check 14.5.1 -> OK): the
      *> format of IF prints "IF condition-1 THEN statement-1", so the
      *> integer literal 5 after THEN is no statement. The same
      *> refusal at every edition: no edition's statement begins with
      *> a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4224A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF W-N = 1 THEN 5 END-IF.
           STOP RUN.
      *>--- test
      *> id: l1_if_format1_arms
      *> rules: [GR-14.9.19.4-1, GR-14.9.19.4-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO §2023:14.9.19.4 GR1 and GR2 — the FORMAT 1 (delimited) rules.
      *> Format 1 is "IF condition-1 THEN statement-1 [ ELSE
      *> statement-2 ] END-IF" (§2023:14.9.19.2), so every IF here carries
      *> its END-IF.
      *> GR1 — "If condition-1 is true, control is transferred to the
      *> first statement of statement-1 and execution continues
      *> according to the rules for each statement specified in
      *> statement-1. The ELSE phrase, if specified, is ignored."
      *> Derived expectation: BOTH statements of statement-1 run IN
      *> ORDER and NO part of statement-2 executes. W-C makes the
      *> second half checkable rather than merely invisible — the
      *> ignored arm would have added 5.
      *> GR2 — "If condition-1 is false, the THEN phrase is ignored. If
      *> the ELSE phrase is specified, control is transferred to the
      *> first statement of statement-2 and execution continues
      *> according to the rules for each statement specified in
      *> statement-2."  Derived expectation: nothing of statement-1
      *> runs and BOTH statements of statement-2 run in order.
      *> GR1-T1/GR1-T2/GR1-C=1 pin GR1; GR2-E1/GR2-E2/GR2-C=1 pin GR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IFF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC 9 VALUE 0.
       01 W-C PIC 9 VALUE 0.
       01  W-C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO W-X.
           MOVE 0 TO W-C.
           IF W-X = 1 THEN
               DISPLAY "GR1-T1"
               ADD 1 TO W-C
               DISPLAY "GR1-T2"
           ELSE
               DISPLAY "GR1-E1"
               ADD 5 TO W-C
           END-IF.
           MOVE W-C TO W-C-E
           DISPLAY "GR1-C=" W-C-E.
           MOVE 0 TO W-X.
           MOVE 0 TO W-C.
           IF W-X = 1 THEN
               DISPLAY "GR2-T1"
               ADD 5 TO W-C
           ELSE
               DISPLAY "GR2-E1"
               ADD 1 TO W-C
               DISPLAY "GR2-E2"
           END-IF.
           MOVE W-C TO W-C-E
           DISPLAY "GR2-C=" W-C-E.
           EXIT PROGRAM.
       END PROGRAM L1IFF01.
      *>--- test
      *> id: l1_if_format2_arms
      *> rules: [GR-14.9.19.4-3, GR-14.9.19.4-5, GR-14.9.19.4-7]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO §2023:14.9.19.4 GR3, GR5 and GR7 — the FORMAT 2 (historic)
      *> rules. Format 2 has NO END-IF (§2023:14.9.19.2): the IF statement is
      *> terminated by the terminal separator period of its sentence,
      *> and that is the only thing separating these three rules from
      *> their Format 1 twins — so no IF in this program is written
      *> with an END-IF.
      *> GR3 — "If condition-1 is true and statement-1 is specified,
      *> control is transferred to the first statement of statement-1
      *> ... The ELSE phrase, if specified, is ignored."
      *> GR5 — "If condition-1 is false and statement-2 is specified,
      *> the THEN phrase is ignored, control is transferred to the
      *> first statement of statement-2, and execution continues
      *> according to the rules for each statement specified in
      *> statement-2."
      *> GR7 — "If condition-1 is false and the ELSE phrase is not
      *> specified, the THEN phrase is ignored."  Derived expectation:
      *> the statement is a complete no-op — nothing of the THEN phrase
      *> runs, nothing is substituted for the absent ELSE, and the next
      *> sentence runs normally.
      *> W-C makes the ignored arms checkable: each would have added 5.
      *> GR3-T1/GR3-C=1 pin GR3; GR5-E1/GR5-E2/GR5-C=1 pin GR5; a
      *> GR7-C=0 with no GR7-T1 line pins GR7. The optional word THEN
      *> is written on the GR3 and GR5 sentences and omitted on the
      *> GR7 one (§2023:5.2.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IFF02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC 9 VALUE 0.
       01 W-C PIC 9 VALUE 0.
       01  W-C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO W-X.
           MOVE 0 TO W-C.
           IF W-X = 1 THEN
               DISPLAY "GR3-T1"
               ADD 1 TO W-C
           ELSE
               DISPLAY "GR3-E1"
               ADD 5 TO W-C.
           MOVE W-C TO W-C-E
           DISPLAY "GR3-C=" W-C-E.
           MOVE 0 TO W-X.
           MOVE 0 TO W-C.
           IF W-X = 1 THEN
               DISPLAY "GR5-T1"
               ADD 5 TO W-C
           ELSE
               DISPLAY "GR5-E1"
               ADD 1 TO W-C
               DISPLAY "GR5-E2".
           MOVE W-C TO W-C-E
           DISPLAY "GR5-C=" W-C-E.
           MOVE 0 TO W-X.
           MOVE 0 TO W-C.
           IF W-X = 1
               DISPLAY "GR7-T1"
               ADD 5 TO W-C.
           MOVE W-C TO W-C-E
           DISPLAY "GR7-C=" W-C-E.
           EXIT PROGRAM.
       END PROGRAM L1IFF02.
      *>--- test
      *> id: pb414_next_sentence_last_sentence_inline
      *> rules: [GR-14.9.19.4-4, GR-14.9.19.4-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB414 - NEXT SENTENCE inside an inline PERFORM in the LAST sentence of a paragraph, both arms,
      *> at --std 2002 (NEXT SENTENCE is flagged ARCHAIC with COBOL0903 at 2023 only; at --std 85 these IFs are
      *> refused, because each has END-IF: §1985:VI.6.16.3 SR3, COBOL7486, kb/Work PB5798).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.9.19.4 GR4 - "If condition-1 is true and NEXT SENTENCE is specified in the THEN phrase, the ELSE
      *>                  phrase, if specified, is ignored and control is transferred to an implicit CONTINUE
      *>                  statement immediately preceding the next separator period."
      *> 14.9.19.4 GR6 - "If condition-1 is false and NEXT SENTENCE is specified in the ELSE phrase, the THEN
      *>                  phrase is ignored and control is transferred to an implicit CONTINUE statement
      *>                  immediately preceding the next separator period."
      *> The two arms state ONE transfer, so both are measured: GR4-P writes it in the THEN phrase and GR6-P in
      *> the ELSE phrase. In each the ENTIRE paragraph is one sentence, so "the next separator period" is the
      *> period after the trailing DISPLAY: everything remaining in the paragraph - the rest of the inline
      *> PERFORM's body, the rest of its iterations, and the trailing DISPLAY - is skipped. An enclosing inline
      *> PERFORM is not a scope the rule knows about; it is part of the sentence being left.
      *> CTL-P is the CONTROL: the same statement in a paragraph with a SECOND sentence, where the transfer
      *> lands on that sentence boundary and CTL-SENT2 runs. It pins the arm that was already correct, so a
      *> regression on either side is visible here.
      *> K is 9(1) and the loop runs while K <= 3, so iteration 1 prints and iteration 2 transfers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB414NEXTSENT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       GR4-P.
           MOVE 0 TO K
           PERFORM UNTIL K > 3
               ADD 1 TO K
               IF K = 2 NEXT SENTENCE END-IF
               DISPLAY "GR4-IT " K
           END-PERFORM
           DISPLAY "GR4-TAIL".
       GR6-P.
           MOVE 0 TO K
           PERFORM UNTIL K > 3
               ADD 1 TO K
               IF K NOT = 2 CONTINUE ELSE NEXT SENTENCE END-IF
               DISPLAY "GR6-IT " K
           END-PERFORM
           DISPLAY "GR6-TAIL".
       CTL-P.
           MOVE 0 TO K
           PERFORM UNTIL K > 3
               ADD 1 TO K
               IF K = 2 NEXT SENTENCE END-IF
               DISPLAY "CTL-IT " K
           END-PERFORM
           DISPLAY "CTL-TAIL".
           DISPLAY "CTL-SENT2".
       END-P.
           DISPLAY "END".
           GOBACK.
       END PROGRAM PB414NEXTSENT85.
      *>--- test
      *> id: pb396-if-empty-consequent
      *> rules: [SR-14.9.19.3-1, FMT-14.9.13.2, FMT-14.9.19.2]
      *> portable: unverified
      *>---
      *> kb/Work PB396. ISO 14.9.19.2 Format 1 prints `IF condition-1 THEN statement-1 [ ELSE statement-2 ] END-IF`
      *> and Format 2 stacks `{ statement-1 | NEXT SENTENCE }` inside BRACES. MEASURED off the PDF (page 665, printed
      *> folio 635): statement-1 carries NO bracket in Format 1 and is a brace alternative in Format 2. ISO 5.2.6.2
      *> gives the omission licence to BRACKETED portions only and 5.2.6.3 requires one brace alternative to be
      *> explicitly specified, so statement-1 is REQUIRED in both formats; 14.9.19.3 SR1 states the same cardinality a
      *> second way - "Statement-1 and statement-2 represent either one or more imperative statements or a conditional
      *> statement optionally preceded by one or more imperative statements".
      *> The rule is edition-INDEPENDENT: every edition since 1985 prints the same unbracketed operand, so every
      *> edition rejects. Until PB396 the grammar wrote `statementBlock*` at this position and an IF with an empty
      *> consequent compiled to an empty C# block in SILENCE at every --std.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB396IFEMPTYCONSEQUENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X = 1
           END-IF
           DISPLAY "AFTER"
           STOP RUN.
      *>--- test
      *> id: l1_if_else_next_sentence_omissible
      *> rules: [SR-14.9.19.3-3]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.19.3 SR3 (FORMAT 2) — "The ELSE NEXT SENTENCE phrase
      *> may be omitted if it immediately precedes the terminal
      *> separator period of the sentence."
      *> SR3 is a PERMISSION, not a constraint: it forbids nothing, it
      *> obliges the implementation to accept BOTH spellings in that one
      *> position and to give them the SAME meaning. Its testable
      *> content is therefore an EQUIVALENCE, and each W-/O- pair of
      *> lines below is one half of it.
      *> The two meanings are computed independently from the general
      *> rules of §2023:14.9.19.4:
      *>   written form, condition FALSE — GR6: "the THEN phrase is
      *>     ignored and control is transferred to an implicit CONTINUE
      *>     statement immediately preceding the next separator period";
      *>   omitted form, condition FALSE — GR7: "the THEN phrase is
      *>     ignored";
      *>   either form, condition TRUE — GR3: statement-1 runs and "The
      *>     ELSE phrase, if specified, is ignored".
      *> In the position SR3 names, the phrase sits on the terminal
      *> period of its own sentence, so both forms continue with the
      *> next sentence and the W- and O- lines must pair up exactly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IFN02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
      *> FALSE — the phrase WRITTEN, immediately before the period.
           MOVE 0 TO W-X.
           IF W-X = 1
               DISPLAY "W-FALSE-THEN"
           ELSE
               NEXT SENTENCE.
           DISPLAY "W-FALSE-NEXT".
      *> FALSE — the same sentence with the phrase OMITTED.
           MOVE 0 TO W-X.
           IF W-X = 1
               DISPLAY "O-FALSE-THEN".
           DISPLAY "O-FALSE-NEXT".
      *> TRUE — the phrase WRITTEN; the ELSE phrase is ignored.
           MOVE 1 TO W-X.
           IF W-X = 1
               DISPLAY "W-TRUE-THEN"
           ELSE
               NEXT SENTENCE.
           DISPLAY "W-TRUE-NEXT".
      *> TRUE — the same sentence with the phrase OMITTED.
           MOVE 1 TO W-X.
           IF W-X = 1
               DISPLAY "O-TRUE-THEN".
           DISPLAY "O-TRUE-NEXT".
           EXIT PROGRAM.
       END PROGRAM L1IFN02.
