*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb483-control-final-placement
*> rules: [GR-13.18.16.4-2, FMT-13.18.16.2]
*> portable: unverified
*>---
      *> ISO 13.18.16.2 (CONTROL clause general format, rendered from the PDF): the second operand form is
      *> FINAL [ data-name-1 ] ... - FINAL once, as the FIRST operand; the ellipsis applies only to the
      *> bracket enclosing data-name-1 (5.2.7).  13.18.16.4 GR2: "FINAL, if specified, is associated with the
      *> highest level in the hierarchy."  CONTROLS ARE FINAL FINAL WS-K writes FINAL twice - a second FINAL
      *> level that could never break - and is COBOL2421 (kb/Work PB483).  The positive twin is
      *> conformance/85/pb483_control_final_first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB483NFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb483nff.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROLS ARE FINAL FINAL WS-K
           PAGE LIMIT IS 30 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: rw_suppress
*> rules: [SR-13.18.16.3-1, GR-13.18.16.4-3, GR-13.18.16.4-5, SR-13.18.57.3-11, FMT-14.9.45.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.45 SUPPRESS statement. A USE BEFORE REPORTING procedure
      *> (§2023:14.9.49 Format 2) on the detail group executes SUPPRESS PRINTING
      *> for the rows flagged hidden (WS-HIDE = 1). Per §2023:14.9.45.4 GR3 the
      *> statement inhibits ONLY: (a) printing the group's lines, (b) any
      *> page advance, (c) NEXT GROUP, (d) LINE-COUNTER changes. It does
      *> NOT inhibit sum-counter accumulation (§2023:13.18.54.4 GR7) nor the
      *> end-of-group sum reset (GR2) — only PRESENT WHEN / OCCURS DEPENDING
      *> absence skips the reset (GR10), which this program does not use.
      *> Proof: the amount of the SUPPRESSED middle row (20) never prints as
      *> a detail line, yet it STILL rolls into the group-1 control total, so
      *> the control footing prints TOTAL=060 (= 10 + 20 + 30), not 040.
      *> GR2 (current instance only) is exercised too: SUPPRESS is executed
      *> conditionally per GENERATE, so the surrounding shown rows print.
      *> PLACEMENT (kb/Work PB484). The report's FIRST printed line is the first line of the file:
      *> a line number IS a page line number (ISO 13.18.35.4 GR6 - "the report's LINE-COUNTER is set
      *> equal to that line number and the line is now printed on the page at that vertical location"),
      *> and GR7's "Any unoccupied lines on the page result in a blank line" fixes the blanks above it.
      *> Here the first body group is a control heading, the chronologically first body group on the
      *> page, so GR5 b) 3 gives it the FIRST DETAIL integer, 3: lines 1 and 2 are unoccupied and blank,
      *> GROUP-1 prints on line 3, and every later relative line follows at LINE-COUNTER + 1 (GR7 b)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSUPPRESS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rw-suppress.rpt".
           SELECT RBACK ASSIGN TO "rw-suppress.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-SUP.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 WS-GRP  PIC 9  VALUE 0.
       01 WS-AMT  PIC 99 VALUE 0.
       01 WS-HIDE PIC 9  VALUE 0.
       01 WS-EOF  PIC 9  VALUE 0.
       REPORT SECTION.
       RD R-SUP CONTROL IS WS-GRP
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 TYPE CH LINE PLUS 1.
          02 COLUMN 1 PIC X(6) VALUE "GROUP-".
          02 COLUMN 7 PIC 9 SOURCE IS WS-GRP.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "AMT=".
          02 COLUMN 5 PIC 99 SOURCE IS WS-AMT.
       01 TYPE CF WS-GRP LINE PLUS 1.
          02 COLUMN 1 PIC X(6) VALUE "TOTAL=".
          02 COLUMN 7 PIC 999 SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUP-SECTION SECTION.
           USE BEFORE REPORTING DET-A.
       SUP-PARA.
           IF WS-HIDE = 1
               SUPPRESS PRINTING
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-SUP.
           MOVE 1 TO WS-GRP.
           MOVE 10 TO WS-AMT. MOVE 0 TO WS-HIDE. GENERATE DET-A.
           MOVE 20 TO WS-AMT. MOVE 1 TO WS-HIDE. GENERATE DET-A.
           MOVE 30 TO WS-AMT. MOVE 0 TO WS-HIDE. GENERATE DET-A.
           MOVE 2 TO WS-GRP.
           MOVE 5 TO WS-AMT.  MOVE 0 TO WS-HIDE. GENERATE DET-A.
           TERMINATE R-SUP.
           CLOSE RPT.
           OPEN INPUT RBACK.
           PERFORM UNTIL WS-EOF = 1
               READ RBACK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "L=" RB-REC
               END-READ
           END-PERFORM.
           CLOSE RBACK.
           GOBACK.
END PROGRAM RWSUPPRESS.
*>--- test
*> id: pb205_control_ref_mod
*> rules: [SR-13.18.16.3-1, SR-13.18.16.3-4, SR-13.18.16.3-6, GR-13.18.16.4-1, GR-13.18.16.4-3, GR-13.18.16.4-5, SR-13.18.54.3-8, SR-13.18.57.3-10]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 13.18.16.3 SR4: "Data-name-1 may be reference-modified. If it is,
      *> leftmost-position and length shall be integer literals." 13.18.16.4 GR3
      *> then defines the prior control as "having the same data description as
      *> the corresponding data item" - for a reference-modified operand that is
      *> the 8.4.3.3.4 GR5 unique data item, THE SLICE. So a control break is
      *> sensed on the slice, never on the whole item.
      *>
      *> This witness puts TWO control operands over ONE physical item, which
      *> SR6 expressly permits ("Two or more instances of data-name-1 in the
      *> same clause may, however, refer to the same physical data item or to
      *> overlapping data items"), and it is the shape that separates the rule
      *> from the defect: before kb/Work PB205 the ref-mod was dropped at
      *> capture, so BOTH operands bound to the whole 6-character CX, every
      *> GENERATE broke, and both TYPE CF operands matched control level 0 by
      *> NAME - the minor footing never printed at all.
      *>
      *> It also exercises the two sibling clauses that name a control operand
      *> the same way: 13.18.57.3 SR10 ("Each data-name-1 ... shall be the same
      *> as one of the operands of the CONTROL clause"; ref-mod permitted, same
      *> integer-literal restriction) on each TYPE CF, and 13.18.54.3 SR8 on
      *> SUM ... RESET ON - whose operand is the MAJOR control while the counter
      *> prints in the MINOR footing, the level ordering SR8 requires ("If the
      *> current report group is a control footing, its level of control shall
      *> be a lower level than that of data-name-3").
      *>
      *> The omitted length CX(4:) is 8.4.3.3.2's bracketed [ length ]: the
      *> slice "extends from and includes the position identified by
      *> leftmost-position up to and including the rightmost position"
      *> (8.4.3.3.4 rule 5c), i.e. positions 4-6.
      *>
      *> NO PAGE CLAUSE, DELIBERATELY: 13.18.39.4 GR2a - "If integer-1 is not
      *> specified, the report consists of a single page of indefinite length" -
      *> so no page-fit or FIRST DETAIL geometry enters the
      *> expected output and every line below is derived from the CONTROL / SUM
      *> rules alone. The readback SKIPS ALL-SPACE LINES for the same reason, and
      *> that is not cosmetic: this compiler currently places the FIRST body group
      *> one line too low - 13.18.35.4 GR5c gives an unpaged relative group the
      *> line number LINE-COUNTER + integer-2, and 14.9.21.4 GR1b sets
      *> LINE-COUNTER to zero at INITIATE, so LINE PLUS 1 is line 1 and there is
      *> no blank line above it, while the emitted file carries one (the paged
      *> twin of the same +1 is visible in 2002/rw_suppress_bare.out, where
      *> FIRST DETAIL 3 lands the first group on line 4 against GR5b3). That
      *> placement bug is a DIFFERENT mechanism; a witness that leans on a second
      *> gap stops witnessing the moment that gap closes, so this one asserts the
      *> sequence of PRINTED lines and nothing about their vertical position.
      *>
      *> Expected, derived (LINE PLUS 1 per group; counters M = SUM reset at its
      *> own group per 13.18.54.4 GR2, R = SUM RESET ON the major control, J =
      *> the major footing's SUM; adds happen with the detail, after the break
      *> processing of 14.9.16.4 GR5a):
      *>   G1 AAA|111 10  first GENERATE saves the priors      -> AMT=10
      *>   G2 AAA|222 20  minor breaks (111 -> 222)            -> MIN=010 RUN=010
      *>                                                          AMT=20
      *>   G3 AAA|222 05  no break                             -> AMT=05
      *>   G4 BBB|111 30  major breaks (AAA -> BBB): footings
      *>                  print minor then major (13.14)       -> MIN=025 RUN=035
      *>                                                          MAJ=035
      *>                                                          AMT=30
      *>   G5 BBB|111 40  no break                             -> AMT=40
      *>   TERMINATE      as a highest-level break (GR5)       -> MIN=070 RUN=070
      *>                                                          MAJ=070
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205CTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb205-control-ref-mod.rpt".
           SELECT RBACK ASSIGN TO "pb205-control-ref-mod.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 CX      PIC X(6) VALUE SPACES.
       01 WS-AMT  PIC 99   VALUE 0.
       01 WS-EOF  PIC 9    VALUE 0.
       REPORT SECTION.
       RD R-1 CONTROLS ARE CX(1:3) CX(4:).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "AMT=".
          02 COLUMN 5 PIC 99 SOURCE IS WS-AMT.
       01 TYPE CF CX(4:) LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "MIN=".
          02 COLUMN 5 PIC 999 SUM WS-AMT.
          02 COLUMN 9 PIC X(4) VALUE "RUN=".
          02 COLUMN 13 PIC 999 SUM WS-AMT RESET ON CX(1:3).
       01 TYPE CF CX(1:3) LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "MAJ=".
          02 COLUMN 5 PIC 999 SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           MOVE "AAA111" TO CX
           MOVE 10 TO WS-AMT
           GENERATE DET-A
           MOVE "AAA222" TO CX
           MOVE 20 TO WS-AMT
           GENERATE DET-A
           MOVE "AAA222" TO CX
           MOVE 5 TO WS-AMT
           GENERATE DET-A
           MOVE "BBB111" TO CX
           MOVE 30 TO WS-AMT
           GENERATE DET-A
           MOVE "BBB111" TO CX
           MOVE 40 TO WS-AMT
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           OPEN INPUT RBACK
           PERFORM UNTIL WS-EOF = 1
               READ RBACK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       IF RB-REC NOT = SPACES
                           DISPLAY "L=" RB-REC
                       END-IF
               END-READ
           END-PERFORM
           CLOSE RBACK
           GOBACK.
END PROGRAM PB205CTL.
*>--- test
*> id: pb205-control-operand-report-section
*> rules: [SR-13.18.16.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.16.3 SR2: "Data-name-1 shall not be defined in the report
      *> section."
      *> MEASURED BEFORE kb/Work PB205: rejected, but under the WRONG RULE - a
      *> report-section name is not in the storage forest, so the operand failed
      *> ordinary name resolution and drew the 8.4.2.1 unresolved-operand
      *> diagnostic. Right verdict, wrong rule, and it would have changed meaning
      *> the day report-section names became resolvable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb205n3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS RS-ITEM.
       01 DET-A TYPE DE LINE PLUS 1.
          02 RS-ITEM COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb177-control-occurs
*> rules: [SR-13.18.16.3-3]
*> portable: unverified
*>---
      *> ISO 13.18.16.3 SR3: "Data-name-1 shall not be subject to any OCCURS clauses." Unscreened until
      *> kb/Work PB177 arm C - measured: it compiled and ran silently. SR3 is also the clause TWO shipping
      *> diagnostics MISCITED (an unresolvable CONTROL operand, and a float/INDEX one) - a real clause
      *> answering a different question, the failure mode CLAUDE.md rule 1 names. Both are repaired.
      *> ⛔ THE OCCURS SITS ON AN 05-LEVEL ENTRY, DELIBERATELY. The first cut of this witness wrote
      *> "01 CG OCCURS 3 TIMES.", which 13.18.38.3 SR1 a) forbids outright ("The OCCURS clause shall not be
      *> specified in a data description entry that: a) Has a level-number of 01, 66, 77, or 88") - so the
      *> program was nonconforming for a reason unrelated to the rule under test, and green only because that
      *> rule is unscreened here (registered and scheduled to P14 Step 0b, the SR census). A negative fixture
      *> must isolate ITS rule; one that leans on a second gap stops witnessing the moment that gap closes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb177n3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CG.
          05 CR OCCURS 3 TIMES.
             10 CT PIC X(3).
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           CONTROL IS CT
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb205-control-operand-subscripted
*> rules: [SR-13.18.16.3-3]
*> portable: unverified
*>---
      *> A SUBSCRIPTED control operand is never legal, and it takes two rules to
      *> say so: ISO 13.18.16.3 SR3 - "Data-name-1 shall not be subject to any
      *> OCCURS clauses" - bars the case where the item HAS an OCCURS, and
      *> 8.4.2.3.3 SR2 - a subscripted reference requires the entry to "contain
      *> an OCCURS clause or [be] subordinate to a data description entry that
      *> contains an OCCURS clause" - bars the case where it has none. Between
      *> them no legal subscripted spelling exists.
      *> MEASURED BEFORE kb/Work PB205: the subscript was DROPPED at capture with
      *> the ref-mod (DataBinder.KeyReference keeps only qualification), so the
      *> clause bound as CONTROL IS CT and only the SR3 shape screen fired - on
      *> the item, never on the written subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb205n4.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CG.
          05 CR OCCURS 3 TIMES.
             10 CT PIC X(3).
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS CT(2).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb205-control-ref-mod-not-literal
*> rules: [SR-13.18.16.3-4]
*> portable: unverified
*>---
      *> ISO 13.18.16.3 SR4: "Data-name-1 may be reference-modified. If it is,
      *> leftmost-position and length shall be integer literals." A data-name
      *> leftmost-position is exactly what the second sentence forbids, and the
      *> reason is 13.18.16.4 GR3: the prior control has "the same data
      *> description as the corresponding data item", so the slice's extent has
      *> to be fixed at compile time.
      *> MEASURED BEFORE kb/Work PB205: accepted SILENTLY - the whole ref-mod was
      *> dropped at capture (DataBinder.KeyReference keeps only the qualification
      *> suffix), so the clause bound as CONTROL IS CX and the restriction had
      *> nothing to screen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb205n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 WS-N   PIC 9 VALUE 1.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS CX(WS-N:3).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb3960-control-refmod-zero-length
*> rules: [SR-13.18.16.3-4]
*> portable: unverified
*>---
      *> kb/Work PB3960, review finding R1-1. ISO 13.18.16.3 SR4: "Data-name-1
      *> may be reference-modified. If it is, leftmost-position and length shall
      *> be integer literals." (cite.py --check OK.) ZERO is a figurative
      *> constant (8.8.1.1), not an integer literal, so CONTROL IS CX(1:ZERO) is
      *> refused. The lexical reader took the rewritten ZERO_ARITH token's text
      *> "0" for the literal 0 and accepted a zero-length control silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3960N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3960n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS CX(1:ZERO).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb3960-control-refmod-zero-start
*> rules: [SR-13.18.16.3-4]
*> portable: unverified
*>---
      *> kb/Work PB3960, review finding R1-1. ISO 13.18.16.3 SR4: "Data-name-1
      *> may be reference-modified. If it is, leftmost-position and length shall
      *> be integer literals." (cite.py --check OK.) ZERO is a figurative
      *> constant (8.8.1.1), not an integer literal, so CONTROL IS CX(ZERO:2) is
      *> refused by SR4 itself. Before the fix the lexical reader took the
      *> rewritten token's text "0" for the literal and the refusal was the
      *> range screen's COBOL2670 quoting "CX(0:2)", text the program never wrote.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3960N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3960n3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS CX(ZERO:2).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb177-control-variable-length-group
*> rules: [SR-13.18.16.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.16.3 SR7: "Data-name-1 shall not reference a variable-length group." Until kb/Work PB177
      *> arm C this compiled and then staged a RUNTIME Tier-C loud - but SR7 is a SYNTAX rule, so the verdict
      *> is a compile-time rejection; an emitter loud is a backstop, never the verdict.
      *> CG here IS a variable-length group per 8.5.1.12.1 (a DYNAMIC LENGTH elementary item is subordinate).
      *> Its sibling fixture pb177-control-occurs-depending carries the SR5 shape, which SR7 does NOT cover.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb177n5.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CG.
          05 CT PIC X DYNAMIC LENGTH.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           CONTROL IS CG
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           GOBACK.
