      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_5_2_2
      *> rules: [1985-FMT-X.5.2.2]
      *> portable: unverified
      *>---
      *> §1985:X.5.2.2 (THE CALL STATEMENT). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL0900 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBPRG" USING "ABC".
           STOP RUN.
      *>--- test
      *> id: w85_1985-FMT-X_5_2_2
      *> rules: [1985-FMT-X.5.2.2]
      *> accept: [85]
      *>---
      *> 1985-FMT-X.5.2.2 (THE CALL STATEMENT, general
      *>   format): an accepted program of the legal forms.
      *>   Format 1 (CALL literal-1 USING identifier-2 ON
      *>   OVERFLOW ... END-CALL) and format 2 (CALL
      *>   identifier-1 USING BY REFERENCE identifier-2 BY
      *>   CONTENT identifier-2 ON EXCEPTION ... NOT ON
      *>   EXCEPTION ... END-CALL) both translate and run.
      *> Derivation (§1985:X.5.2.4 GR14: "If the BY CONTENT
      *>   phrase is specified or implied for a parameter, the
      *>   called program cannot change the value of this
      *>   parameter as referenced in the CALL statement's
      *>   USING phrase"): CALSUBA moves 123 to its parameter,
      *>   which is passed by reference (§1985:X.5.2.4 GR12:
      *>   "If neither the BY CONTENT nor the BY REFERENCE
      *>   phrase is specified prior to the first parameter,
      *>   the BY REFERENCE phrase is assumed."), so A=123.
      *>   The program exists, so neither ON OVERFLOW nor ON
      *>   EXCEPTION is executed; CALSUBB runs and the NOT ON
      *>   EXCEPTION imperative statement is: NOT EXCEPTION.
      *>   CALSUBB moves its second parameter (B, XYZ) to its
      *>   first (A, by reference): A=XYZ, then moves 789 to
      *>   the second, passed by content, so B stays XYZ.
      *> How it can fail: a compiler that rejects either
      *>   format, passes B by reference (B=789) or executes
      *>   ON OVERFLOW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME  PIC X(7) VALUE "CALSUBB".
       01  WS-A     PIC X(3) VALUE "ABC".
       01  WS-B     PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "CALSUBA" USING WS-A
               ON OVERFLOW DISPLAY "OVERFLOW"
           END-CALL.
           DISPLAY "A=" WS-A.
           CALL WS-NAME USING BY REFERENCE WS-A BY CONTENT WS-B
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "NOT EXCEPTION"
           END-CALL.
           DISPLAY "A=" WS-A.
           DISPLAY "B=" WS-B.
           EXIT PROGRAM.
       END PROGRAM W85CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALSUBA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A      PIC X(3).
       PROCEDURE DIVISION USING L-A.
       SUBA-PARA.
           MOVE "123" TO L-A.
           EXIT PROGRAM.
       END PROGRAM CALSUBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALSUBB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A      PIC X(3).
       01  L-B      PIC X(3).
       PROCEDURE DIVISION USING L-A L-B.
       SUBB-PARA.
           MOVE L-B TO L-A.
           MOVE "789" TO L-B.
           EXIT PROGRAM.
       END PROGRAM CALSUBB.
      *>--- test
      *> id: 1985-GR-X_5_2_4-1
      *> rules: [1985-GR-X.5.2.4-1]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR1 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(6) VALUE "SUBTWO".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBTWO".
           CALL "SUBONE".
           CALL WS-NAME.
           MOVE "SUBONE" TO WS-NAME.
           CALL WS-NAME.
           DISPLAY "BACK IN MAIN".
           EXIT PROGRAM.
       END PROGRAM MAINPRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBONE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "IN SUBONE".
           EXIT PROGRAM.
       END PROGRAM SUBONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTWO.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "IN SUBTWO".
           EXIT PROGRAM.
       END PROGRAM SUBTWO.
      *>--- test
      *> id: g85_f21_07
      *> rules: [1985-GR-X.5.2.4-10, 1985-GR-X.5.2.4-16]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR10 - "This correspondence is positional and not
      *> by name equivalence": the caller passes P-ONE then P-TWO; the
      *> called program G85F2157 declares the same two names but lists
      *> them as USING P-TWO P-ONE, so its P-TWO is the caller's P-ONE
      *> and its P-ONE is the caller's P-TWO. The CALLEE lines show the
      *> swapped values, and its MOVE to its P-TWO reaches the caller's
      *> P-ONE (CALLER P-ONE XXX). Matching by name would print the
      *> values unswapped and change the caller's P-TWO.
      *> §1985:X.5.2.4 GR16 - "The END-CALL phrase delimits the scope of
      *> the CALL statement": both CALLs succeed, so their ON OVERFLOW
      *> or ON EXCEPTION phrase is ignored (GR2); the DISPLAY after
      *> END-CALL in each IF is outside the CALL and runs. Without the
      *> delimiting it would belong to that imperative-statement-1 and
      *> not run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2107.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P-ONE PIC X(3) VALUE "111".
       01  P-TWO PIC X(3) VALUE "222".
       01  WS-FLAG PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF WS-FLAG = 1
               CALL "G85F2157" USING P-ONE P-TWO
                   ON OVERFLOW DISPLAY "OVERFLOW"
               END-CALL
               DISPLAY "AFTER END-CALL 1"
           END-IF.
           DISPLAY "CALLER P-ONE " P-ONE.
           DISPLAY "CALLER P-TWO " P-TWO.
           MOVE "333" TO P-TWO.
           IF WS-FLAG = 1
               CALL "G85F2157" USING P-ONE P-TWO
                   ON EXCEPTION DISPLAY "EXCEPTION"
               END-CALL
               DISPLAY "AFTER END-CALL 2"
           END-IF.
           DISPLAY "CALLER P-ONE " P-ONE.
           DISPLAY "CALLER P-TWO " P-TWO.
           EXIT PROGRAM.
       END PROGRAM G85F2107.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2157.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-ONE PIC X(3).
       01  P-TWO PIC X(3).
       PROCEDURE DIVISION USING P-TWO P-ONE.
       SUB-P.
           DISPLAY "CALLEE P-ONE " P-ONE.
           DISPLAY "CALLEE P-TWO " P-TWO.
           MOVE "XXX" TO P-TWO.
           EXIT PROGRAM.
       END PROGRAM G85F2157.
      *>--- test
      *> id: g85_bf31_08
      *> rules: [1985-GR-X.5.2.4-11]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR11 - "The values of the parameters referenced
      *> in the USING phrase of the CALL statement are made available
      *> to the called program at the time the CALL statement is
      *> executed." Before each of three CALLs the caller changes
      *> BF31-R (by reference, GR12 default) and BF31-C (BY CONTENT):
      *> the called program must see the values current at that CALL:
      *> 001/ONE1, 002/TWO2, 037/LAST. A callee that saw the first
      *> call's values, a stale BY CONTENT copy, or initial values
      *> fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3108.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-R PIC 9(3).
       01  BF31-C PIC X(4).
       01  BF31-R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO BF31-R.
           MOVE "ONE1" TO BF31-C.
           CALL "G85BF3108S" USING BF31-R BY CONTENT BF31-C.
           MOVE 2 TO BF31-R.
           MOVE "TWO2" TO BF31-C.
           CALL "G85BF3108S" USING BY REFERENCE BF31-R
                                    BY CONTENT BF31-C.
           MOVE 37 TO BF31-R.
           MOVE "LAST" TO BF31-C.
           CALL "G85BF3108S" USING BF31-R BY CONTENT BF31-C.
           MOVE BF31-R TO BF31-R-E
           DISPLAY "MAIN R=" BF31-R-E " C=" BF31-C.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3108S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-R-E PIC ZZ9.
       LINKAGE SECTION.
       01  L-R PIC 9(3).
       01  L-C PIC X(4).
       PROCEDURE DIVISION USING L-R L-C.
       S-PARA.
           MOVE L-R TO L-R-E
           DISPLAY "SUB R=" L-R-E " C=" L-C.
           EXIT PROGRAM.
       END PROGRAM G85BF3108S.
       END PROGRAM G85BF3108.
      *>--- test
      *> id: 1985-GR-X_5_2_4-13
      *> rules: [1985-GR-X.5.2.4-13]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR13 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(5) VALUE "AAAAA".
       01  WS-B PIC X(5) VALUE "CCCCC".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBPG" USING WS-A BY REFERENCE WS-B.
           DISPLAY WS-A.
           DISPLAY WS-B.
           EXIT PROGRAM.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(5).
       01  LK-B.
           05  LK-B1 PIC X(2).
           05  LK-B2 PIC X(3).
       PROCEDURE DIVISION USING LK-A LK-B.
       P1.
           DISPLAY LK-A.
           DISPLAY LK-B.
           MOVE "BBBBB" TO LK-A.
           MOVE "ZZ" TO LK-B1.
           EXIT PROGRAM.
       END PROGRAM SUBPG.
      *>--- test
      *> id: 1985-GR-X_5_2_4-14
      *> rules: [1985-GR-X.5.2.4-14]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR14 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-VAL PIC X(5) VALUE "AAAAA".
       01  WS-TWO PIC X(5) VALUE "CCCCC".
       01  WS-REF PIC X(5) VALUE "RRRRR".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPROG" USING BY CONTENT WS-VAL WS-TWO
                                BY REFERENCE WS-REF.
           DISPLAY WS-VAL.
           DISPLAY WS-TWO.
           DISPLAY WS-REF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-VAL PIC X(5).
       01  LK-TWO PIC X(5).
       01  LK-REF PIC X(5).
       PROCEDURE DIVISION USING LK-VAL LK-TWO LK-REF.
       SUB-PARA.
           DISPLAY LK-VAL.
           DISPLAY LK-TWO.
           MOVE "BBBBB" TO LK-VAL.
           MOVE "DDDDD" TO LK-TWO.
           MOVE "SSSSS" TO LK-REF.
           DISPLAY LK-VAL.
           DISPLAY LK-TWO.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
