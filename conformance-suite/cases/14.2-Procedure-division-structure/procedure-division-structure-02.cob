      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5084-perform-other-independent-segment
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.3.2: a PERFORM in an independent
      *>   segment has within its range "Sections and/or paragraphs wholly
      *>   contained in the same independent segment as that PERFORM
      *>   statement" or non-independent ones. The PERFORM in segment 50
      *>   names a section of segment 60. Expected: COBOL6877 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084PO.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO P-50.
       S-50 SECTION 50.
       P-50.
           PERFORM S-60.
           STOP RUN.
       S-60 SECTION 60.
       P-60.
           DISPLAY "60".
      *>--- test
      *> id: pb5084-perform-two-independent-segments
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.3.2: a PERFORM in a section that is
      *>   not in an independent segment has within its range only
      *>   "Sections and/or paragraphs wholly contained in a single
      *>   independent segment" or non-independent ones. PERFORM S-60 THRU
      *>   S-70 spans segments 60 and 70. Expected: COBOL6877 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084P2.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM S-60 THRU S-70.
           STOP RUN.
       S-60 SECTION 60.
       P-60.
           DISPLAY "60".
       S-70 SECTION 70.
       P-70.
           DISPLAY "70".
      *>--- test
      *> id: pb5084-section-segment-number-out-of-range
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.2.3 SR1: "The segment-number must be
      *>   an integer ranging in value from 0 through 99." Expected:
      *>   COBOL6819 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084NSS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS 49.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       ERR-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION 100.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5084-sort-input-spans-segments
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.3.4: "If a SORT statement appears in a
      *>   section that is not an independent segment, then any input
      *>   procedures or output procedures referenced by that SORT
      *>   statement must appear" totally within non-independent segments
      *>   or "Wholly contained in a single independent segment." INPUT
      *>   PROCEDURE S-60 THRU S-70 spans segments 60 and 70. Expected:
      *>   COBOL6877 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084SI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "PB5084WK".
           SELECT IN-FILE ASSIGN TO "PB5084IN".
           SELECT OUT-FILE ASSIGN TO "PB5084OT".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(5).
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               INPUT PROCEDURE IS S-60 THRU S-70 GIVING OUT-FILE.
           STOP RUN.
       S-60 SECTION 60.
       P-60.
           MOVE "A" TO SORT-REC.
           RELEASE SORT-REC.
       S-70 SECTION 70.
       P-70.
           MOVE "B" TO SORT-REC.
           RELEASE SORT-REC.
      *>--- test
      *> id: pb5084_independent_segment_called_last_used_85
      *> rules: [FMT-14.2.1]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5084 - 1985 XVI.1.4.3 resets an independent segment
      *>   on a transfer "from a segment with a different
      *>   segment-number" of the program; a CALL that re-enters a
      *>   program is not one: 1985 X.5.2.4 GR5 "On all other entries
      *>   into the called program, the state of the program ...
      *>   remains unchanged from its state when last exited." The first
      *>   section of PB5084IN is independent
      *>   segment 60, so its second call takes the ALTERed GO TO.
      *>   Expected: "INNER INITIAL" then "INNER LAST-USED". Fails if
      *>   the second CALL returns the segment to its initial state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084CL.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           CALL "PB5084IN".
           CALL "PB5084IN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084IN.
       PROCEDURE DIVISION.
       IND-SEC SECTION 60.
       SW.
           GO TO P-1.
       P-1.
           DISPLAY "INNER INITIAL".
           ALTER SW TO PROCEED TO P-2.
           EXIT PROGRAM.
       P-2.
           DISPLAY "INNER LAST-USED".
           EXIT PROGRAM.
       END PROGRAM PB5084IN.
       END PROGRAM PB5084CL.
      *>--- test
      *> id: pb5084_independent_segment_initial_state_85
      *> rules: [FMT-14.2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB5084 - 1985 XVI.1.4.3: an independent segment (50
      *>   through 99, XVI.3.2.4 GR3) "is also in its initial state"
      *>   when control reaches it from another segment by an explicit
      *>   transfer (PERFORM IND-A twice; GO TO C-SW twice), by a SORT
      *>   entering its input procedure (IND-S) and by falling through
      *>   (M-FALL into IND-F), and "in its last-used state" when
      *>   control returns to it implicitly (PERFORM HELPER from C-SW's
      *>   segment). VI.6.7.4 GR1: the initial state returns an
      *>   ALTERed GO TO to its written target. The fixed segment 40
      *>   (FIX-A) keeps its ALTER. Fails if a re-entered independent
      *>   segment prints ALTERED, or C-SW forgets its ALTER across the
      *>   PERFORM.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084IS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "PB5084WK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  FCNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM IND-A.
           PERFORM IND-A.
           PERFORM FIX-A.
           PERFORM FIX-A.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               INPUT PROCEDURE IS IND-S
               OUTPUT PROCEDURE IS OUT-S.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               INPUT PROCEDURE IS IND-S
               OUTPUT PROCEDURE IS OUT-S.
           GO TO C-SW.
       M-BACK.
           ADD 1 TO CNT.
           IF CNT < 2 GO TO C-SW.
       M-FALL.
           EXIT.
       IND-F SECTION 80.
       F-SW.
           GO TO F-INIT.
       F-INIT.
           DISPLAY "F INITIAL".
           ALTER F-SW TO PROCEED TO F-ALT.
           GO TO F-NEXT.
       F-ALT.
           DISPLAY "F ALTERED".
       F-NEXT.
           ADD 1 TO FCNT.
           IF FCNT < 2 GO TO M-FALL.
           EXIT PROGRAM.
       IND-C SECTION 70.
       C-SW.
           GO TO C-INIT.
       C-INIT.
           DISPLAY "C INITIAL".
           ALTER C-SW TO PROCEED TO C-ALT.
           PERFORM HELPER.
           GO TO C-SW.
       C-ALT.
           DISPLAY "C ALTERED".
           GO TO M-BACK.
       IND-A SECTION 60.
       A-SW.
           GO TO A-INIT.
       A-INIT.
           DISPLAY "A INITIAL".
           ALTER A-SW TO PROCEED TO A-ALT.
           GO TO A-END.
       A-ALT.
           DISPLAY "A ALTERED".
       A-END.
           EXIT.
       FIX-A SECTION 40.
       X-SW.
           GO TO X-INIT.
       X-INIT.
           DISPLAY "X INITIAL".
           ALTER X-SW TO PROCEED TO X-ALT.
           GO TO X-END.
       X-ALT.
           DISPLAY "X ALTERED".
       X-END.
           EXIT.
       IND-S SECTION 90.
       S-SW.
           GO TO S-INIT.
       S-INIT.
           DISPLAY "S INITIAL".
           MOVE "AAAAA" TO SORT-REC.
           RELEASE SORT-REC.
           ALTER S-SW TO PROCEED TO S-ALT.
           GO TO S-END.
       S-ALT.
           DISPLAY "S ALTERED".
       S-END.
           EXIT.
       OUT-S SECTION.
       O-1.
           RETURN SORT-FILE AT END GO TO O-END.
           DISPLAY "RETURNED " SORT-REC.
           GO TO O-1.
       O-END.
           EXIT.
       HELP-SEC SECTION.
       HELPER.
           DISPLAY "HELPER".
       END PROGRAM PB5084IS.
      *>--- test
      *> id: pb5084_segment_numbers_in_range_85
      *> rules: [FMT-14.2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB5084 - the X3.23-1985 Segmentation module ranges:
      *>   SEGMENT-LIMIT 1 through 49 (XVI.2.3.3 SR1), a section 0
      *>   through 99 (XVI.3.2.3 SR1), a declarative section less than
      *>   50 (SR3). Each bound is written at its limit. Expected: "OK".
      *>   It fails if a number at its limit is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084SR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS 49.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       ERR-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION 99.
       MAIN-PARA.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM PB5084SR.
      *>--- test
      *> id: pb5380_perform_iteration_last_used_85
      *> rules: [FMT-14.2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB5380 - 1985 XVI.1.4.3 puts an independent segment in
      *>   its last-used state when "Control is transferred implicitly
      *>   to that segment from a segment with a different
      *>   segment-number". Under an iterative PERFORM each execution
      *>   of the range after the first is entered from the control
      *>   mechanism of the PERFORM (1985 IV.4.4.2 GR1), an implicit
      *>   transfer, so the ALTER of the earlier execution stands. The
      *>   first execution is entered by the PERFORM statement itself,
      *>   an explicit transfer: initial. TIMES, UNTIL and VARYING.
      *>   Expected: S60 INITIAL, S60 ALTERED, S60 ALTERED (TIMES);
      *>   S60 INITIAL, S60 ALTERED (UNTIL, a new PERFORM statement);
      *>   T70 INITIAL 1, T70 ALTERED 2 (VARYING). Fails if a later
      *>   iteration resets the segment (a second INITIAL in a row).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5380IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       01  K-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 0.
       M1.
           DISPLAY "TIMES".
           PERFORM S60 3 TIMES.
           DISPLAY "UNTIL".
           MOVE 0 TO K.
           PERFORM S60 UNTIL K > 1.
           DISPLAY "VARYING".
           PERFORM T70 VARYING K FROM 1 BY 1 UNTIL K > 2.
           EXIT PROGRAM.
       S60 SECTION 60.
       G1.
           GO TO A1.
       A1.
           DISPLAY "S60 INITIAL".
           ALTER G1 TO PROCEED TO B1.
           GO TO E1.
       B1.
           DISPLAY "S60 ALTERED".
       E1.
           ADD 1 TO K.
       T70 SECTION 70.
       G2.
           GO TO A2.
       A2.
           MOVE K TO K-E
           DISPLAY "T70 INITIAL " K-E.
           ALTER G2 TO PROCEED TO B2.
           GO TO E2.
       B2.
           MOVE K TO K-E
           DISPLAY "T70 ALTERED " K-E.
       E2.
           EXIT.
       END PROGRAM PB5380IT.
      *>--- test
      *> id: pb5901-using-by-reference-at-85
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> A refusal at 85 (kb/Work PB5901). The 1985 Procedure
      *> Division header has one form, PROCEDURE DIVISION [USING
      *> {data-name-1} ...] (§1985:X.5.1, "The Procedure Division is
      *> identified by, and must begin with, the following header",
      *> cite.py --check OK; the format read on the rendered page),
      *> with no BY phrase. The using-phrase's [BY REFERENCE] is
      *> printed from 2002 (§2023:14.2.1, "where using-phrase is",
      *> cite.py --check OK). This program writes BY REFERENCE in its
      *> header, so WiseOwl refuses it at 85 with COBOL0900; it
      *> compiles from 2002 (pb5901_using_by_reference).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5901M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ITEM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P0.
           CALL "PB5901S" USING W-ITEM.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5901S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE L1.
       P1.
           EXIT PROGRAM.
       END PROGRAM PB5901S.
       END PROGRAM PB5901M.
      *>--- test
      *> id: pb5901-using-reference-without-by-at-85
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> A refusal at 85 (kb/Work PB5901): the same header as
      *> pb5901-using-by-reference-at-85 with the optional word BY
      *> left out (§2023:14.2.1 underlines REFERENCE, not BY). The
      *> 1985 header, PROCEDURE DIVISION [USING {data-name-1} ...]
      *> (§1985:X.5.1, "The Procedure Division is identified by, and
      *> must begin with, the following header", cite.py --check OK),
      *> has no REFERENCE phrase either, so WiseOwl refuses it at 85
      *> with COBOL0900.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5901N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ITEM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P0.
           CALL "PB5901T" USING W-ITEM.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5901T.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(3).
       PROCEDURE DIVISION USING REFERENCE L1.
       P1.
           EXIT PROGRAM.
       END PROGRAM PB5901T.
       END PROGRAM PB5901N.
      *>--- test
      *> id: pb5901_using_by_reference
      *> rules: [FMT-14.2.1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> The control of pb5901-using-by-reference-at-85 (kb/Work
      *> PB5901). From 2002 the using-phrase prints [BY REFERENCE]
      *> (§2023:14.2.1, "where using-phrase is", cite.py --check OK),
      *> and a BY REFERENCE formal shares its argument's storage:
      *> §2023:14.2.3 GR4, "Both the BY REFERENCE and the BY VALUE
      *> phrases are transitive across the parameters that follow
      *> them" (cite.py --check OK). The callee stores XYZ into L1,
      *> so the caller's W-ITEM prints XYZ. Why it can fail: a
      *> compiler that refuses the phrase, or passes a copy, prints
      *> nothing or ABC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5901P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ITEM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P0.
           CALL "PB5901Q" USING W-ITEM.
           DISPLAY W-ITEM.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5901Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE L1.
       P1.
           MOVE "XYZ" TO L1.
           EXIT PROGRAM.
       END PROGRAM PB5901Q.
       END PROGRAM PB5901P.
      *>--- test
      *> id: pb5987-declaratives-first-legal
      *> rules: [FMT-14.2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB5987. The legal side of the ordering rule (§1985:IV.6.4.1.1, §2023:14.3): the DECLARATIVES portion
      *> first, then the nondeclarative sections, whose paragraphs run in order; the declarative never runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5987OK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5987OK.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "MAIN-P".
       SUB-P.
           DISPLAY "SUB-P".
       NEXT-S SECTION.
       NEXT-P.
           DISPLAY "NEXT-S".
           EXIT PROGRAM.
       END PROGRAM PB5987OK.
