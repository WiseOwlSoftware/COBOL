      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1154-perform-f3-sr15-exception-name-repeat
      *> rules: [SR-14.9.28.3-15]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR15 — "All instances of an exception-name shall be
      *> specified only once in a format 3 PERFORM statement unless done so in
      *> conjunction with different file-names." EC-SIZE is written in two WHEN
      *> phrases with no file-name, so the second instance is the violation.
      *>   cite.py: OK  §2023:14.9.28.3 SR15  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1600, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-SIZE
               DISPLAY "A"
           WHEN EC-SIZE
               DISPLAY "B"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1-perform-f3-sr16-non-io-name
      *> rules: [SR-14.9.28.3-16]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR16 — "If file-name-2 is specified,
      *> exception-name-2 shall begin with the COBOL characters
      *> 'EC-I-O'." EC-BOUND-SUBSCRIPT is a catalogued §2023:14.6.13.1
      *> exception-name that does NOT begin with those characters, so
      *> pairing it with FILE violates the rule.
      *> The accept half is pinned by
      *> conformance:cases/14.9.28-PERFORM/l1_perform_f3_when_file_ec_io_prefix.
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFN16A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfn16a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EC-BOUND-SUBSCRIPT FILE F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1-perform-f3-sr16-user-name
      *> rules: [SR-14.9.28.3-16]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR16 — the OPEN-FAMILY case, and the one that
      *> separates the rule the standard wrote from the two plausible
      *> substitutes. SR16 tests the WRITTEN NAME's leading characters;
      *> EC-USER-MINE is a legal level-3 user-defined exception-name
      *> (§2023:14.6.13.1.1: "shall start with the characters 'EC-USER-' and
      *> end with a suffix containing only … basic letters, basic
      *> digits, and the hyphen and underscore"), so it resolves — and
      *> it still does not begin with 'EC-I-O', so pairing it with FILE
      *> violates SR16.
      *> An implementation that instead asked "is this name in the I-O
      *> CATEGORY / in the I-O part of the catalog" cannot decide this
      *> case at all, because the EC-USER- family is OPEN and cannot be
      *> enumerated — which is why this witness exists alongside
      *> l1-perform-f3-sr16-non-io-name.
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFN16B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfn16b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EC-USER-MINE FILE F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1_perform_f3_when_file_ec_io_prefix
      *> rules: [SR-14.9.28.3-16]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR16 — "If file-name-2 is specified,
      *> exception-name-2 shall begin with the COBOL characters
      *> 'EC-I-O'."
      *>
      *> The rule is a PREFIX test on the written name, not a
      *> "belongs to the I-O category" test and not a "is a catalogued
      *> I-O name" test — either of which would be a plausible but
      *> DIFFERENT rule. This golden pins the ACCEPT half on the two
      *> shapes that separate the three readings:
      *>   WHEN EC-I-O FILE F1        — the level-2 name itself, which
      *>     begins with the characters and is not a level-3 I-O
      *>     condition, so a level-3-only reading would reject it;
      *>   WHEN EC-I-O-AT-END FILE F2 — an ordinary level-3 I-O name.
      *> The REJECT half is
      *> tests/conformance/negative/l1-perform-f3-sr16-*, which pairs
      *> FILE with a non-I-O catalogued name AND with an open-family
      *> EC-USER- name; the latter is the case a catalog-membership
      *> implementation cannot decide, because §2023:14.6.13.1.1's
      *> EC-USER- family is open and cannot be enumerated.
      *>
      *> The antecedent is read correctly too: it is conditioned on
      *> file-name-2, so the file-name-1 arm (WHEN EXCEPTION
      *> {file-name-1}…) carries no exception-name and is not subject
      *> to it — that arm is exercised by
      *> conformance:cases/14.9.28-PERFORM/l1_perform_f3_when_file_repeat_licensed's
      *> negative siblings.
      *>
      *> SR14 is separately satisfied — F1 and F2 each appear once.
      *> SR15 is separately satisfied — each name appears once.
      *>
      *> The observable is a third WHEN on a user-defined exception
      *> raised by imperative-statement-1, so no file is ever opened
      *> and the run is deterministic (§2023:14.6.13.1.1 makes user-defined
      *> exceptions nonfatal; §2023:14.9.28.4 GR20 then reaches SR16-AFTER).
      *>
      *> EDITION: the exception-checking PERFORM is new in COBOL-2023
      *> (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFS16.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfs16a.txt".
           SELECT F2 ASSIGN TO "l1pfs16b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       FD F2.
       01 R-F2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               RAISE EXCEPTION EC-USER-SRONESIX
           WHEN EC-I-O FILE F1
               DISPLAY "SR16-IO"
           WHEN EC-I-O-AT-END FILE F2
               DISPLAY "SR16-ATEND"
           WHEN EC-USER-SRONESIX
               DISPLAY "SR16-PREFIX-OK"
           END-PERFORM.
           DISPLAY "SR16-AFTER".
           GOBACK.
       END PROGRAM L1PFS16.
      *>--- test
      *> id: pb212-perform-varying-alphanumeric
      *> rules: [SR-14.9.28.3-2]
      *> portable: unverified
      *>---
      *> ISO 14.9.28.3 SR2: "Each identifier shall reference a numeric
      *> elementary item described in the data division." A PIC X induction
      *> variable used to compile and throw at run time (the PB210-PB212
      *> sibling sweep).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 P PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING P FROM 1 BY 1 UNTIL P > "2"
               DISPLAY "X"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: pb215-perform-varying-index-data-item
      *> rules: [SR-14.9.28.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB215. ISO 13.18.60.3 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation condition, an
      *> intrinsic function argument" ... - no PERFORM entry. 13.18.38.3 r7 lists
      *> "the VARYING phrase of a PERFORM statement" for an index-NAME only, and
      *> 14.9.28.3 SR2: "Each identifier shall reference a numeric elementary
      *> item". One operand context served both lists, so FROM/BY IDX computed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB215N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 V PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           SET IDX TO 2
           PERFORM VARYING V FROM IDX BY 1 UNTIL V > 6
               DISPLAY "V=" V
           END-PERFORM
           STOP RUN.
      *>--- test
      *> id: pb215-perform-varying-target-alphanumeric
      *> rules: [SR-14.9.28.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB215 (sibling sweep). 14.9.28.3 SR2: "Each identifier shall
      *> reference a numeric elementary item" - the induction variable too. The
      *> SET-receiver resolution applied no class screen, so a PIC X induction
      *> variable compiled clean and died at run time (NotImplemented: arithmetic
      *> into a non-fixed-point target) where 4.2.2 wants a compile-time error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB215N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AX PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING AX FROM 1 BY 1 UNTIL AX > "3"
               DISPLAY "AX=" AX
           END-PERFORM
           STOP RUN.
      *>--- test
      *> id: pb432_varying_brace_group
      *> rules: [SR-14.9.28.3-3, SR-14.9.28.3-4, SR-14.9.28.3-5, FMT-14.9.28.2, 1985-SR-VI.6.21.3-1, 1985-SR-VI.6.21.3-5, 1985-SR-VI.6.21.3-7, 1985-SR-VI.6.21.3-8, 1985-GR-VI.6.21.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB432 — the §2023:14.9.28.2 varying-phrase FROM/BY brace group, every alternative it prints,
      *> at the edition the phrase has existed at since. Rendered from the printed page 683 / PDF 713:
      *>     VARYING {identifier-2|index-name-1} FROM {identifier-3|index-name-2|literal-1}
      *>             [ BY {identifier-4|literal-2} ] UNTIL condition-1
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULES AND NOT FROM A RUN:
      *>
      *> A  literal-1 written as the FIGURATIVE ZERO. §2023:14.9.28.3 SR3 restricts every literal in this phrase to
      *>    NUMERIC, which is exactly the precondition of §2023:8.3.3.6.3 SR1 ("If the literal is restricted to a
      *>    numeric literal, the only figurative constant permitted is ZERO"), so ZERO is admitted and denotes 0
      *>    (§2023:8.3.3.6.4). §2023:14.9.28.4 GR13a initializes I to 0; GR13 e) tests I > 3 before each iteration and augments by
      *>    1 after it, so the body runs for I = 0,1,2,3 => NA = 4. This spelling used to be a hard PARSE ERROR.
      *> B  the plural spelling ZEROS is the same figurative constant (§2023:8.3.3.6.2 Format 1) => NB = 3 (I = 0,1,2).
      *> C  a SIGNED literal-2. §2023:8.3.3.3.2 SR2 makes the sign part of the literal, so -1 is literal-2 and not
      *>    an expression; GR12's augment value is then -1 and the induction variable DECREMENTS: I = 5,4,3,2,1
      *>    => NC = 5.
      *> D  index-name-2 in the FROM phrase. GR12: "the occurrence number corresponding to the value of the index
      *>    referenced by the index-name ... is referred to as the initialization value", and SET IX2 TO 2 makes
      *>    that occurrence number 2, so IX1 runs 2,3,4 => ND = 3.
      *> E  identifier-3 and identifier-4. GR12 re-reads the BY operand at every augment, and nothing changes it
      *>    here, so I = 4,8,12 and the test I > 12 ends it => NE = 3.
      *>
      *>   NA=   4 NB=   3 NC=   5 ND=   3 NE=   3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB432BRACE85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(4) OCCURS 10 TIMES INDEXED BY IX1 IX2.
       01 I PIC S9(4).
       01 P4 PIC 9(4) VALUE 4.
       01 NA PIC 9(4) VALUE 0.
       01 NB PIC 9(4) VALUE 0.
       01 NC PIC 9(4) VALUE 0.
       01 ND PIC 9(4) VALUE 0.
       01 NE PIC 9(4) VALUE 0.
       01  NA-E PIC ZZZ9.
       01  NB-E PIC ZZZ9.
       01  NC-E PIC ZZZ9.
       01  ND-E PIC ZZZ9.
       01  NE-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING I FROM ZERO BY 1 UNTIL I > 3
               ADD 1 TO NA
           END-PERFORM.
           PERFORM VARYING I FROM ZEROS BY 1 UNTIL I > 2
               ADD 1 TO NB
           END-PERFORM.
           PERFORM VARYING I FROM 5 BY -1 UNTIL I < 1
               ADD 1 TO NC
           END-PERFORM.
           SET IX2 TO 2.
           PERFORM VARYING IX1 FROM IX2 BY 1 UNTIL IX1 > 4
               ADD 1 TO ND
           END-PERFORM.
           PERFORM VARYING I FROM P4 BY P4 UNTIL I > 12
               ADD 1 TO NE
           END-PERFORM.
           MOVE NA TO NA-E
           MOVE NB TO NB-E
           MOVE NC TO NC-E
           MOVE ND TO ND-E
           MOVE NE TO NE-E
           DISPLAY "NA=" NA-E " NB=" NB-E " NC=" NC-E " ND=" ND-E " NE="
               NE-E.
           EXIT PROGRAM.
       END PROGRAM PB432BRACE85.
      *>--- test
      *> id: pb432-varying-operand-rules
      *> rules: [SR-14.9.28.3-4, SR-14.9.28.3-5, SR-14.9.28.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB432 — ISO §2023:14.9.28.3 SR6: "The literal in the BY phrase shall not be zero." It is
      *> unconditional and it is the one operand rule whose absence changed a program's OUTCOME rather than
      *> its legality: §2023:14.9.28.4 GR12 makes the augment value zero, so the induction variable never changes
      *> and the UNTIL condition can never become true through the phrase — a guaranteed non-terminating loop.
      *> This program used to compile at every --std; it only ever returned because of the counter guard below,
      *> which fired with N = 11 while the loop was still running.
      *> The other six lettered obligations of SR4 and SR5 report the same COBOL2120 with their own rule
      *> named; the positive coverage of every legal operand shape is tests/conformance/85/
      *> pb432_varying_brace_group.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB432NEGSR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 0.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING I FROM 1 BY 0 UNTIL I > 5
               ADD 1 TO N
               IF N > 10
                   EXIT PERFORM
               END-IF
           END-PERFORM
           STOP RUN.
      *>--- test
      *> id: l1_perform_varying_six_after
      *> rules: [SR-14.9.28.3-9, GR-14.9.28.4-13]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR9 — "At least six AFTER phrases shall be
      *> permitted in varying-phrase."
      *>
      *> A MINIMUM-CAPACITY rule: the only way to discharge it is to
      *> write the sixth AFTER phrase and run it. But "it parses" is
      *> not what the rule buys — a sixth AFTER that parsed and then
      *> nested or reset wrongly would satisfy a parse-only witness and
      *> still be broken, so this program asserts the SEQUENCE that
      *> §2023:14.9.28.4 GR13e prescribes for seven levels.
      *>
      *> Seven induction variables, each FROM 1 BY 1 UNTIL x > 2, so
      *> each admits exactly the values 1 and 2:
      *>
      *>   COUNT — GR13 e) runs the body once per combination of the
      *>   admitted values (step 2's "otherwise b." is the only arm
      *>   that executes it), so 2 ** 7 = 128.
      *>
      *>   SNAP2 — the tuple at the SECOND body execution. GR13 e) 2.
      *>   "otherwise b." increments the induction variable associated
      *>   with the CURRENT condition, and the current condition at the
      *>   moment the body runs is always the rightmost, so the seventh
      *>   variable is the one that varies fastest: 1111112, not
      *>   2111111. This is what a wrongly-NESTED seventh level breaks.
      *>
      *>   FINAL — the values left behind, derived by walking GR13 e)
      *>   2.'s true-branch on the last unwind: I7 reaches 3, so a. sets
      *>   it to its initialization value 1, b. makes condition-6
      *>   current and c. increments I6 to 3; the same three steps then
      *>   repeat leftwards until d. reaches condition-1, which is
      *>   incremented to 3 and, being condition-1, sends execution to
      *>   step 1, where 3 > 2 transfers control to the end. So the
      *>   first variable is left at 3 and every other at its
      *>   initialization value 1: 3111111. This is what a missing
      *>   RESET of an inner level breaks.
      *>
      *> The rule is worded identically in COBOL-85/2002/2014/2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFAF09.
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
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I1 FROM 1 BY 1 UNTIL I1 > 2
                   AFTER I2 FROM 1 BY 1 UNTIL I2 > 2
                   AFTER I3 FROM 1 BY 1 UNTIL I3 > 2
                   AFTER I4 FROM 1 BY 1 UNTIL I4 > 2
                   AFTER I5 FROM 1 BY 1 UNTIL I5 > 2
                   AFTER I6 FROM 1 BY 1 UNTIL I6 > 2
                   AFTER I7 FROM 1 BY 1 UNTIL I7 > 2
               ADD 1 TO CNT
               IF CNT = 2
                   MOVE I1 TO P1
                   MOVE I2 TO P2
                   MOVE I3 TO P3
                   MOVE I4 TO P4
                   MOVE I5 TO P5
                   MOVE I6 TO P6
                   MOVE I7 TO P7
               END-IF
           END-PERFORM.
           MOVE I1 TO Q1.
           MOVE I2 TO Q2.
           MOVE I3 TO Q3.
           MOVE I4 TO Q4.
           MOVE I5 TO Q5.
           MOVE I6 TO Q6.
           MOVE I7 TO Q7.
           DISPLAY "SR9-COUNT=" CNT.
           DISPLAY "SR9-SNAP2=" SNAP2.
           DISPLAY "SR9-FINAL=" FINALT.
           GOBACK.
       END PROGRAM L1PFAF09.
