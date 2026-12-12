      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_4_6_2
      *> rules: [1985-FMT-VII.4.6.2]
      *> accept: [85]
      *>---
      *> §1985:VII.4.6.2 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "TESTF"
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       F1-ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           DISPLAY "DONE".
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM USETST.
      *>--- test
      *> id: g85_bf10_08
      *> rules: [1985-GR-VII.4.6.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.4.6.4 GR1 - "Declarative procedures may be included in any
      *> COBOL source program irrespective of whether the program contains or is
      *> contained within another program. A declarative is invoked when any of
      *> the conditions described in the USE statement which prefaces the
      *> declarative occurs while the program is being executed. Only a
      *> declarative within the separately compiled program that contains the
      *> statement which caused the qualifying condition is invoked ..."
      *> G85BF1008 (with a declarative) contains G85BF1008I (with its own
      *> declarative); G85BF1008S is a second separately compiled program in the
      *> same source, with its own declarative. Each opens its own sequential
      *> file, reads the one record it wrote, then causes the at end condition (I-O status 10, §1985:VII.1.3.5) with no
      *> AT END phrase (legal because an applicable USE exists).
      *>   MAIN-DECL / INNER-DECL / SEP-DECL 10 : each program's own
      *>     declarative runs for its own statement, in the containing program,
      *>     the contained one and the separately compiled one.
      *>   ... RESUMED : control returns to the next executable statement
      *>     after the input-output statement (§1985:VII.4.6.4 GR6: 10 is not a
      *>     critical status, which only 3x and 4x are).
      *> The CALLer's USE ... ON INPUT would qualify for G85BF1008S's input file
      *> too, were declaratives not confined to their own separately compiled
      *> program; it must not run for that file (SEP-DECL alone, once).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1008.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "bf1008m.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS MF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MF
           LABEL RECORDS ARE STANDARD.
       01  MF-REC                 PIC X(8).
       WORKING-STORAGE SECTION.
       01  MF-ST                  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       M-D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       M-D-P.
           DISPLAY "MAIN-DECL " MF-ST.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-1.
           OPEN OUTPUT MF.
           MOVE "M001DATA" TO MF-REC.
           WRITE MF-REC.
           CLOSE MF.
           OPEN INPUT MF.
           READ MF.
           DISPLAY "MAIN READ " MF-REC.
           READ MF.
           DISPLAY "MAIN RESUMED".
           CLOSE MF.
           CALL "G85BF1008I".
           CALL "G85BF1008S".
           DISPLAY "MAIN END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1008I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "bf1008i.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IF1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1
           LABEL RECORDS ARE STANDARD.
       01  IF1-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  IF1-ST                 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       I-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IF1.
       I-D-P.
           DISPLAY "INNER-DECL " IF1-ST.
       END DECLARATIVES.
       I-MAIN SECTION.
       I-1.
           OPEN OUTPUT IF1.
           MOVE "I001DATA" TO IF1-REC.
           WRITE IF1-REC.
           CLOSE IF1.
           OPEN INPUT IF1.
           READ IF1.
           DISPLAY "INNER READ " IF1-REC.
           READ IF1.
           DISPLAY "INNER RESUMED".
           CLOSE IF1.
           EXIT PROGRAM.
       END PROGRAM G85BF1008I.
       END PROGRAM G85BF1008.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1008S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "bf1008s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           LABEL RECORDS ARE STANDARD.
       01  SF-REC                 PIC X(8).
       WORKING-STORAGE SECTION.
       01  SF-ST                  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       S-D-P.
           DISPLAY "SEP-DECL " SF-ST.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-1.
           OPEN OUTPUT SF.
           MOVE "S001DATA" TO SF-REC.
           WRITE SF-REC.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF.
           DISPLAY "SEP READ " SF-REC.
           READ SF.
           DISPLAY "SEP RESUMED".
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM G85BF1008S.
      *>--- test
      *> id: 1985-GR-VII_4_6_4-2
      *> rules: [1985-GR-VII.4.6.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.4.6.4 GR2: "Within a declarative procedure, there
      *> must be no reference to any nondeclarative procedures." The
      *> legal form: the USE procedure references only declarative
      *> procedures (a PERFORM of SQ-ERR-NOTE and a GO TO SQ-ERR-END).
      *> The second READ finds no next record (I-O status 10,
      *> §1985:VII.1.3.5) and has no AT END phrase, so the USE procedure
      *> runs (GR5), and control returns to the DISPLAY after the READ
      *> (GR6). WiseOwl warns (COBOL2375) on the violating form, a
      *> reference to a nondeclarative procedure (docs/CONFORMANCE.md
      *> D-DECLREF; kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFSQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "drefsq.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " SQ-STATUS.
           PERFORM SQ-ERR-NOTE.
           GO TO SQ-ERR-END.
       SQ-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       SQ-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       SQ-ERR-END.
           EXIT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           DISPLAY "READ 1 STATUS " SQ-STATUS " " SQ-REC.
           READ SQ-FILE.
           DISPLAY "READ 2 STATUS " SQ-STATUS.
           CLOSE SQ-FILE.
           EXIT PROGRAM.
       END PROGRAM DREFSQ.
      *>--- test
      *> id: 1985-GR-VII_4_6_4-2-nondeclarative-reference
      *> rules: [1985-GR-VII.4.6.4-2]
      *> flag: {kind: syntax, at: [85], why: "the reference to a nondeclarative procedure is found from the names of the program alone"}
      *> control: 1985-GR-VII_4_6_4-2
      *> portable: unverified
      *>---
      *> §1985:VII.4.6.4 GR2: "Within a declarative procedure, there must be no
      *> reference to any nondeclarative procedures." The line whose
      *> sequence number area reads << PERFORMs P-1, a procedure of the
      *> nondeclarative part: the violation. Its control 1985-GR-VII_4_6_4-2
      *> performs a declarative paragraph there. WiseOwl compiles it and
      *> warns (COBOL2375, docs/CONFORMANCE.md D-DECLREF; kb/Work PB4995,
      *> PB5461).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFSQF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "drefsq.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " SQ-STATUS.
<<         PERFORM P-1.
           GO TO SQ-ERR-END.
       SQ-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       SQ-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       SQ-ERR-END.
           EXIT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           DISPLAY "READ 1 STATUS " SQ-STATUS " " SQ-REC.
           READ SQ-FILE.
           DISPLAY "READ 2 STATUS " SQ-STATUS.
           CLOSE SQ-FILE.
           STOP RUN.
      *>--- test
      *> id: w85_pb362_declaratives_reference_boundary
      *> rules: [1985-GR-VII.4.6.4-3, 1985-GR-VIII.4.8.4-3]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb362_declaratives_reference_boundary, whose rows are
      *>   the later editions' successors of the 1985 rows named
      *>   in `rules`.
      *>   §1985:VII.4.6.4 GR3 "Procedure-names associated with a
      *>     USE statement may be referenced in a different
      *>     declarative section"
      *>   §1985:VIII.4.8.4 GR3 "Procedure-names associated with a
      *>     USE statement may be referenced in a different
      *>     declarative section"
      *> ISO §2023:14.9.49.3 SR4 (kb/Work PB362): "Procedure-names within a
      *> declarative section may be referenced in a different declarative
      *> section or in a nondeclarative procedure only with a PERFORM
      *> statement." The LEGAL half of the boundary, executed:
      *>   1. PERFORM DP1 THRU DP2 from the nondeclarative portion. DP1's
      *>      GO TO DP2 is a reference WITHIN its own section, which SR4
      *>      does not restrict. §2023:14.9.28.4 runs DP2's ADD, then control
      *>      returns at the end of DP2: N = 1.
      *>   2. PERFORM D1 (the section): DP1, GO TO DP2, ADD: N = 2.
      *>   3. PERFORM DP3, a paragraph of declarative section D2, whose
      *>      PERFORM DP2 references a DIFFERENT declarative section by
      *>      PERFORM, the one statement SR4 admits: N = 3.
      *> The refused half (a GO TO into a declarative section from outside
      *> it) is conformance:cases/14.9.49-USE/pb362-goto-into-declarative.
      *> EDITION: SR4 is COBOL-85's USE syntax rule, unchanged in 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB362DRB85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb362drb-f1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP1.
           GO TO DP2.
       DP2.
           ADD 1 TO N.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP3.
           PERFORM DP2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1 THRU DP2.
           MOVE N TO N-E
           DISPLAY "AFTER-RANGE N=" N-E.
           PERFORM D1.
           MOVE N TO N-E
           DISPLAY "AFTER-SECTION N=" N-E.
           PERFORM DP3.
           MOVE N TO N-E
           DISPLAY "AFTER-CROSS N=" N-E.
           EXIT PROGRAM.
       END PROGRAM PB362DRB85.
      *>--- test
      *> id: pb344_use_mode_read_exception-use-85
      *> rules: [1985-GR-VII.4.6.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.6.4 GR5: "for any file open in the input mode or
      *> in the process of being opened in the input mode"
      *> §1985:VII.4.6.4 GR5: "for any file open in the output mode
      *> or in the process of being opened in the output mode"
      *> A USE ON INPUT procedure runs for a file open in the input
      *> mode (the READ at the end of the file, with no AT END
      *> phrase, is 10) and a USE ON OUTPUT procedure for a file open
      *> in the output mode (the READ ends 47).
      *> Sibling of the withdrawn pb344_use_mode_read_exception_85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb344u.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 S-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "DECL-IN".
       D-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-OUT-P.
           DISPLAY "DECL-OUT".
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT S.
           MOVE "AAAA" TO S-REC.
           WRITE S-REC.
           CLOSE S.
           OPEN INPUT S.
           READ S.
           DISPLAY "R1=" S-ST.
           READ S.
           DISPLAY "R2=" S-ST.
           CLOSE S.
           OPEN OUTPUT S.
           READ S.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM PB344U.
      *>--- test
      *> id: 1985-GR-VII_4_6_4-6
      *> rules: [1985-GR-VII.4.6.4-6]
      *> accept: [85]
      *>---
      *> §1985:VII.4.6.4 GR6 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c4.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  WS-FLAG PIC X(4) VALUE "INIT".
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           ADD 1 TO USE-COUNT.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE PROCEDURE " USE-COUNT-E " STATUS " SQ-STATUS.
       SQ-ERR-2.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE PROCEDURE " USE-COUNT-E " ENDS".
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-CREATE.
           OPEN OUTPUT SQ-FILE.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
       P-READ.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           DISPLAY "AFTER READ 1 " SQ-REC " STATUS " SQ-STATUS.
           IF SQ-STATUS = "00"
               READ SQ-FILE
               DISPLAY "AFTER READ 2 STATUS " SQ-STATUS
               MOVE "NEXT" TO WS-FLAG
           ELSE
               DISPLAY "ELSE BRANCH".
           DISPLAY "AFTER IF " WS-FLAG.
           CLOSE SQ-FILE.
       P-AGAIN.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           PERFORM P-AT-END.
           DISPLAY "AFTER PERFORM STATUS " SQ-STATUS.
           CLOSE SQ-FILE.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE PROCEDURE RAN " USE-COUNT-E " TIMES".
           EXIT PROGRAM.
       P-AT-END.
           READ SQ-FILE.
       P-NOT-REACHED.
           DISPLAY "FELL THROUGH THE PERFORMED PARAGRAPH".
       END PROGRAM W85C4.
      *>--- test
      *> id: 1985-GR-VII_4_6_4-7
      *> rules: [1985-GR-VII.4.6.4-7]
      *> accept: [85]
      *>---
      *> §1985:VII.4.6.4 GR7 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USENEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO DISK2
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  PASS-SW PIC X VALUE "1".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR1-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR1-PAR.
           DISPLAY "USE1 IN " FS1.
           IF PASS-SW = "1"
               READ F2
               DISPLAY "USE1 AFTER READ F2".
           DISPLAY "USE1 OUT".
       ERR2-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       ERR2-PAR.
           DISPLAY "USE2 " FS2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PAR.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN OUTPUT F2.
           CLOSE F2.
           OPEN INPUT F1.
           OPEN INPUT F2.
           READ F1.
           DISPLAY "BACK 1".
           CLOSE F1.
           OPEN INPUT F1.
           MOVE "2" TO PASS-SW.
           READ F1.
           DISPLAY "BACK 2".
           CLOSE F1.
           CLOSE F2.
           EXIT PROGRAM.
       END PROGRAM USENEST.
      *>--- test
      *> id: g85_bf27_04
      *> rules: [1985-SR-VII.4.6.3-4]
      *> accept: [85]
      *>---
      *> §1985:VII.4.6.3 SR4 - "The words ERROR and EXCEPTION are
      *> synonymous and may be used interchangeably." Two sequential
      *> files, declared alike and driven alike; one declarative is
      *> spelled ERROR, the other EXCEPTION. If either spelling were not
      *> the one USE statement form, that program would be refused or
      *> its handler line would be missing.
      *> DERIVATION.
      *>  Each file holds one record; the second READ has no AT END
      *>  phrase, so §1985:VII.4.4.4 GR10 a/c put the at end value 10
      *>  in the I-O status (VII.1.3.5 "I-O Status = 10") and execute
      *>  the USE procedure for the file (VII.4.6.4 GR5a), which shows
      *>  HANDLER-VIA-...=10. Status 10 is not critical (VII.1.3.5:
      *>  only 3x, 4x and some 9x are), so VII.4.6.4 GR6 returns
      *>  control to the statement after the READ: AFTER-...=10. The
      *>  ERROR and EXCEPTION legs are identical but for the tag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2704.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g85bf2704a.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "g85bf2704b.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "??".
       01  ST2 PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SPELLED-ERROR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       SPELLED-ERROR-PARA.
           DISPLAY "HANDLER-VIA-ERROR=" ST1.
       SPELLED-EXCEPTION-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       SPELLED-EXCEPTION-PARA.
           DISPLAY "HANDLER-VIA-EXCEPTION=" ST2.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P-CREATE.
           OPEN OUTPUT F1 F2.
           MOVE "AAAA" TO R1.
           WRITE R1.
           MOVE "BBBB" TO R2.
           WRITE R2.
           CLOSE F1 F2.
       P-READ.
           OPEN INPUT F1 F2.
           READ F1.
           DISPLAY "F1-REC=" R1.
           READ F1.
           DISPLAY "AFTER-F1=" ST1.
           READ F2.
           DISPLAY "F2-REC=" R2.
           READ F2.
           DISPLAY "AFTER-F2=" ST2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM G85BF2704.
      *>--- test
      *> id: g85_bf28_01
      *> rules: [1985-SR-VII.4.6.3-5, 1985-SR-VII.4.6.3-6, 1985-GR-VII.4.6.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.4.6.3 SR5 - mixed organization in one USE
      *> §1985:VII.4.6.3 SR6 - each mode phrase once in DECLARATIVES
      *> §1985:VII.4.6.4 GR4 - an explicit file-name excludes other USEs
      * SR5: the explicit USE names SQ-A (sequential) and RL-B
      *   (relative, random); the INPUT USE serves SQ-C (sequential) and
      *   IX-D (indexed, random). Fails if the pin refuses the mix, or a
      *   handler does not fire for one of its files (USE-FILES at steps
      *   1-2, USE-INPUT at 3-4).
      * SR6: INPUT, OUTPUT, I-O and EXTEND are each specified once; the
      *   program must be accepted and each mode USE fires (steps 3-7
      *   and the COUNTS line).
      * GR4: SQ-A and RL-B are opened INPUT while an INPUT USE exists;
      *   only USE-FILES may run for them (step 1 SQ-A READ at end 10,
      *   step 2 RL-B random READ of a missing record 23, VIII.1.3.4). A
      *   second handler line, or COUNTS INPUT other than 2, fails it.
      * STEPS 3-7: each mode-scoped USE fires once for a file it serves
      *   and that no explicit USE names (GR5 b-e). Statuses: sequential
      *   READ at end 10 (VII.1.3.5); random READ of a missing key 23;
      *   indexed sequential WRITE out of key order in output or extend
      *   mode 21 (IX.4.9.4 GR17a, IX.1.3.4). Each is 1x/2x, NOT
      *   critical (VII.1.3.5: critical values are 'any that begin with
      *   the digit 3 or 4'), so by GR6 control returns to the statement
      *   after the failing one and its DISPLAY line follows the
      *   handler's line.
      * §1985:VII.4.6.4 GR6: a non-critical status returns control to
      *   the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2801.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-A ASSIGN TO "bf2801a.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT RL-B ASSIGN TO "bf2801b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK-B
               FILE STATUS IS ST-B.
           SELECT SQ-C ASSIGN TO "bf2801c.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-C.
           SELECT IX-D ASSIGN TO "bf2801d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS KY-D
               FILE STATUS IS ST-D.
           SELECT SQ-E ASSIGN TO "bf2801e.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-E.
           SELECT IX-F ASSIGN TO "bf2801f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-F
               FILE STATUS IS ST-F.
           SELECT IX-G ASSIGN TO "bf2801g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-G
               FILE STATUS IS ST-G.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-A.
       01  RC-A PIC X(8).
       FD  RL-B.
       01  RC-B PIC X(8).
       FD  SQ-C.
       01  RC-C PIC X(8).
       FD  IX-D.
       01  RC-D.
           05 KY-D PIC X(4).
           05 DT-D PIC X(4).
       FD  SQ-E.
       01  RC-E PIC X(8).
       FD  IX-F.
       01  RC-F.
           05 KY-F PIC X(4).
           05 DT-F PIC X(4).
       FD  IX-G.
       01  RC-G.
           05 KY-G PIC X(4).
           05 DT-G PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       01  ST-B PIC XX.
       01  ST-C PIC XX.
       01  ST-D PIC XX.
       01  ST-E PIC XX.
       01  ST-F PIC XX.
       01  ST-G PIC XX.
       01  RK-B PIC 9(4).
       01  WS-STEP PIC 9 VALUE 0.
       01  N-FILES PIC 9 VALUE 0.
       01  N-IN PIC 9 VALUE 0.
       01  N-IO PIC 9 VALUE 0.
       01  N-OUT PIC 9 VALUE 0.
       01  N-EXT PIC 9 VALUE 0.
       01  WS-STEP-E PIC X.
       01  N-FILES-E PIC X.
       01  N-IN-E PIC X.
       01  N-IO-E PIC X.
       01  N-OUT-E PIC X.
       01  N-EXT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-FILES SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQ-A RL-B.
       USE-FILES-P.
           ADD 1 TO N-FILES.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-FILES STEP " WS-STEP-E.
       USE-IN SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       USE-IN-P.
           ADD 1 TO N-IN.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-INPUT STEP " WS-STEP-E.
       USE-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O.
       USE-IO-P.
           ADD 1 TO N-IO.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-I-O STEP " WS-STEP-E.
       USE-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       USE-OUT-P.
           ADD 1 TO N-OUT.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-OUTPUT STEP " WS-STEP-E.
       USE-EXT SECTION.
           USE AFTER EXCEPTION PROCEDURE ON EXTEND.
       USE-EXT-P.
           ADD 1 TO N-EXT.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-EXTEND STEP " WS-STEP-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       SETUP-P.
           OPEN OUTPUT SQ-A.
           MOVE "A-REC-01" TO RC-A.
           WRITE RC-A.
           CLOSE SQ-A.
           OPEN OUTPUT RL-B.
           MOVE 1 TO RK-B.
           MOVE "B-REC-01" TO RC-B.
           WRITE RC-B.
           CLOSE RL-B.
           OPEN OUTPUT SQ-C.
           MOVE "C-REC-01" TO RC-C.
           WRITE RC-C.
           CLOSE SQ-C.
           OPEN OUTPUT IX-D.
           MOVE "0001D-01" TO RC-D.
           WRITE RC-D.
           CLOSE IX-D.
           OPEN OUTPUT SQ-E.
           MOVE "E-REC-01" TO RC-E.
           WRITE RC-E.
           CLOSE SQ-E.
           OPEN OUTPUT IX-G.
           MOVE "0005G-01" TO RC-G.
           WRITE RC-G.
           CLOSE IX-G.
           DISPLAY "SETUP " ST-A ST-B ST-C ST-D ST-E ST-G.
       STEP-1.
           MOVE 1 TO WS-STEP.
           OPEN INPUT SQ-A.
           READ SQ-A.
           READ SQ-A.
           DISPLAY "STEP 1 SQ-A STATUS " ST-A.
           CLOSE SQ-A.
       STEP-2.
           MOVE 2 TO WS-STEP.
           OPEN INPUT RL-B.
           MOVE 7 TO RK-B.
           READ RL-B.
           DISPLAY "STEP 2 RL-B STATUS " ST-B.
           CLOSE RL-B.
       STEP-3.
           MOVE 3 TO WS-STEP.
           OPEN INPUT SQ-C.
           READ SQ-C.
           READ SQ-C.
           DISPLAY "STEP 3 SQ-C STATUS " ST-C.
           CLOSE SQ-C.
       STEP-4.
           MOVE 4 TO WS-STEP.
           OPEN INPUT IX-D.
           MOVE "0009" TO KY-D.
           READ IX-D.
           DISPLAY "STEP 4 IX-D STATUS " ST-D.
           CLOSE IX-D.
       STEP-5.
           MOVE 5 TO WS-STEP.
           OPEN I-O SQ-E.
           READ SQ-E.
           READ SQ-E.
           DISPLAY "STEP 5 SQ-E STATUS " ST-E.
           CLOSE SQ-E.
       STEP-6.
           MOVE 6 TO WS-STEP.
           OPEN OUTPUT IX-F.
           MOVE "0002F-01" TO RC-F.
           WRITE RC-F.
           MOVE "0001F-02" TO RC-F.
           WRITE RC-F.
           DISPLAY "STEP 6 IX-F STATUS " ST-F.
           CLOSE IX-F.
       STEP-7.
           MOVE 7 TO WS-STEP.
           OPEN EXTEND IX-G.
           MOVE "0007G-02" TO RC-G.
           WRITE RC-G.
           MOVE "0006G-03" TO RC-G.
           WRITE RC-G.
           DISPLAY "STEP 7 IX-G STATUS " ST-G.
           CLOSE IX-G.
       FINISH.
           MOVE N-FILES TO N-FILES-E
           MOVE N-IN TO N-IN-E
           MOVE N-IO TO N-IO-E
           MOVE N-OUT TO N-OUT-E
           MOVE N-EXT TO N-EXT-E
           DISPLAY "COUNTS FILES " N-FILES-E " INPUT " N-IN-E " I-O "
               N-IO-E
               " OUTPUT " N-OUT-E " EXTEND " N-EXT-E.
           EXIT PROGRAM.
       END PROGRAM G85BF2801.
