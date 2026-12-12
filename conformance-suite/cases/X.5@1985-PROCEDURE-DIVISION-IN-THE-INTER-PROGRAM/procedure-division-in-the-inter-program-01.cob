      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_5_1-1
      *> rules: [1985-GR-X.5.1-1]
      *> accept: [85]
      *>---
      *> §1985:X.5.1 GR1 (PROCEDURE DIVISION IN THE INTER-PROGRAM
      *> COMMUNICATION MODULE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the audit's
      *> draft, confirmed by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM PIC X(5) VALUE "AAAAA".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBPROG" USING BY CONTENT WS-ITEM.
           DISPLAY WS-ITEM.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-ITEM PIC X(5).
       PROCEDURE DIVISION USING LK-ITEM.
       P2.
           DISPLAY LK-ITEM.
           MOVE "BBBBB" TO LK-ITEM.
           DISPLAY LK-ITEM.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
      *>--- test
      *> id: 1985-GR-X_5_1-2
      *> rules: [1985-GR-X.5.1-2]
      *> accept: [85]
      *>---
      *> §1985:X.5.1 GR2 (PROCEDURE DIVISION IN THE INTER-PROGRAM
      *> COMMUNICATION MODULE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the witness-drafting pass (a rule the audit never
      *> drafted) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85PD2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  WS-G-A PIC XX VALUE "12".
           05  WS-G-N PIC 9(4) VALUE 3456.
       01  WS-NUM PIC 9(6) VALUE 654321.
       01  WS-X PIC X(6) IS GLOBAL VALUE "ABCDEF".
       77  WS-77 PIC X(3) VALUE "777".
       01  WS-G-N-E PIC ZZZ9.
       01  WS-NUM-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-1.
           CALL "R85PD2S" USING WS-G WS-NUM
               BY REFERENCE WS-X WS-77.
           MOVE WS-G-N TO WS-G-N-E
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "M OUT " WS-G-A " " WS-G-N-E " " WS-NUM-E " " WS-X
               " " WS-77.
           CALL "R85PD2S" USING WS-G WS-NUM
               BY REFERENCE WS-X WS-77.
           MOVE WS-G-N TO WS-G-N-E
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "M OUT " WS-G-A " " WS-G-N-E " " WS-NUM-E " " WS-X
               " " WS-77.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85PD2S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-N-E PIC ZZZZZ9.
       01  LK-G2-E PIC ZZ9.
       LINKAGE SECTION.
       01  LK-N PIC 9(6).
       01  LK-G.
           05  LK-G1 PIC X(3).
           05  LK-G2 PIC 9(3).
       01  LK-P.
           05  LK-P1 PIC XX.
           05  LK-P2 PIC XX.
           05  LK-P3 PIC XX.
       77  LK-77 PIC X(3).
       PROCEDURE DIVISION USING LK-N LK-G LK-P LK-77.
       SUB-1.
           MOVE LK-N TO LK-N-E
           MOVE LK-G2 TO LK-G2-E
           DISPLAY "S IN  " LK-N-E " " LK-G1 " " LK-G2-E " " LK-P1 "/"
               LK-P2 "/" LK-P3 " " LK-77.
           ADD 1 TO LK-N.
           MOVE "987" TO LK-G1.
           ADD 1 TO LK-G2.
           MOVE LK-P1 TO LK-P2.
           DISPLAY "S GLOBAL " WS-X.
           MOVE "SUB" TO LK-77.
       SUB-EXIT.
           EXIT PROGRAM.
       END PROGRAM R85PD2S.
       END PROGRAM R85PD2.
      *>--- test
      *> id: pb6842_linkage_description_governs_reference_85
      *> rules: [1985-GR-X.5.1-3]
      *> accept: [85]
      *>---
      *> kb/Work PB6842, the portable witness of pb873_signed_argument_image_carried_formal. §1985:X.5.1 GR3
      *> (cite.py OK): "At all times in the called program, references to data-name-1 are resolved in accordance with
      *> the description of the item given in the Linkage Section of the called program." The caller's item AMT is
      *> PIC 9(4)V99 holding 12.34, six digit positions with two after the decimal point. The called program describes
      *> the same storage as LK PIC 9(6), an integer: its references see 1234 (the digits of an unsigned display
      *> item are standard data format), and ADD 1 TO LK makes 1235, which the caller reads back through its own
      *> description as 12.35. No sign or computational usage is involved, so the program shows only numeric-edited
      *> items.
      *>   CALLEE=  1234
      *>   CALLER=  12.35
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT  PIC 9(4)V99 VALUE 12.34.
       01 EC   PIC Z(3)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB6842D" USING AMT.
           MOVE AMT TO EC
           DISPLAY "CALLER=" EC.
           EXIT PROGRAM.
       END PROGRAM PB6842C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EL   PIC Z(5)9.
       LINKAGE SECTION.
       01 LK   PIC 9(6).
       PROCEDURE DIVISION USING LK.
       SUB-PARA.
           MOVE LK TO EL
           DISPLAY "CALLEE=" EL.
           ADD 1 TO LK.
           EXIT PROGRAM.
       END PROGRAM PB6842D.
      *>--- test
      *> id: 1985-GR-X_5_1-4
      *> rules: [1985-GR-X.5.1-4]
      *> portable: unverified
      *>---
      *> §1985:X.5.1 GR4 (PROCEDURE DIVISION IN THE INTER-PROGRAM
      *> COMMUNICATION MODULE). A refusal: the rule forbids line 10 of
      *> the program below, and WiseOwl refuses it at 85 with COBOL2746
      *> there; a compiler that accepts it fails. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SUBPGM.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 LINKAGE SECTION.
000600 01  LK-A PIC X(4).
000700 01  LK-B PIC X(4).
000800 PROCEDURE DIVISION USING LK-A.
000900 P1.
001000     MOVE "ABCD" TO LK-B.
001100     EXIT PROGRAM.
      *>--- test
      *> id: g85_f21_06
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *>---
      *> §1985:X.5.1 GR4 - Linkage Section items of the called program
      *> G85F2156 may be referenced when they are (a) operands of the
      *> USING phrase of its Procedure Division header (LK-A, LK-B,
      *> LK-C, LK-D, LK-E: five data-names, the level 1 minimum the rule
      *> states for both USING phrases), (b) subordinate to such an
      *> operand (LK-A1, LK-A2), (c) defined by a REDEFINES or RENAMES
      *> whose object is such an item (LK-R, LK-RN), (d) subordinate to
      *> an item of (c) (LK-R1, LK-R2), or (e) condition-names or
      *> index-names of such items (LK-A1-OK, LK-IX). Every reference
      *> must translate and resolve to the caller's storage (X.5.1 GR2,
      *> by reference): the lines show the caller's values, and the
      *> MOVE to LK-E is seen by the caller as E AFTER Z. A compiler
      *> that refuses any of these references, or resolves one to
      *> other storage, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2106.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(5) VALUE "OK123".
       01  WS-B PIC X(3) VALUE "BBB".
       01  WS-C PIC 9(3) VALUE 42.
       01  WS-D PIC X(2) VALUE "DD".
       01  WS-E PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "G85F2156" USING WS-A WS-B WS-C WS-D WS-E.
           DISPLAY "E AFTER " WS-E.
           EXIT PROGRAM.
       END PROGRAM G85F2106.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2156.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-A2-E1 PIC X.
       01  LK-C-E PIC ZZ9.
       LINKAGE SECTION.
       01  LK-A.
           05  LK-A1 PIC X(2).
               88  LK-A1-OK VALUE "OK".
           05  LK-A2 PIC 9 OCCURS 3 TIMES INDEXED BY LK-IX.
       66  LK-RN RENAMES LK-A1.
       01  LK-R REDEFINES LK-A.
           05  LK-R1 PIC X(3).
           05  LK-R2 PIC X(2).
       01  LK-B PIC X(3).
       01  LK-C PIC 9(3).
       01  LK-D PIC X(2).
       01  LK-E PIC X.
       PROCEDURE DIVISION USING LK-A LK-B LK-C LK-D LK-E.
       SUB-P.
           DISPLAY "A " LK-A.
           DISPLAY "A1 " LK-A1.
           IF LK-A1-OK
               DISPLAY "COND OK"
           ELSE
               DISPLAY "COND NOT OK".
           SET LK-IX TO 2.
           MOVE LK-A2 (LK-IX) TO LK-A2-E1
           DISPLAY "A2 " LK-A2-E1.
           DISPLAY "R " LK-R.
           DISPLAY "R1 " LK-R1.
           DISPLAY "R2 " LK-R2.
           DISPLAY "RN " LK-RN.
           DISPLAY "B " LK-B.
           MOVE LK-C TO LK-C-E
           DISPLAY "C " LK-C-E.
           DISPLAY "D " LK-D.
           DISPLAY "E " LK-E.
           MOVE "Z" TO LK-E.
           EXIT PROGRAM.
       END PROGRAM G85F2156.
      *>--- test
      *> id: pb5846-linkage-refmod-not-referenceable
      *> rules: [1985-GR-X.5.1-4]
      *> portable: unverified
      *>---
      *> §1985:X.5.1 GR4 (cite.py --check: OK): Linkage items may be
      *> referenced within the Procedure Division "if, and only if"
      *> they meet the rule's legs; §2023:13.7.3 SR4 is the same rule.
      *> L2 is in no leg (it is no USING operand, no subordinate of
      *> one, no redefinition or renaming of one), and a data-name
      *> written as a reference-modification position is a reference
      *> within the Procedure Division, so the program is refused with
      *> COBOL2746 as `DISPLAY L2-N` is (kb/Work PB5846). The control,
      *> pb5846-linkage-using-operand-position, names L2 in USING and
      *> is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           CALL "PB5846R" USING W-T.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
           DISPLAY L1 (L2-N:1).
           EXIT PROGRAM.
       END PROGRAM PB5846R.
       END PROGRAM PB5846B.
      *>--- test
      *> id: pb5846-linkage-subscript-not-referenceable
      *> rules: [1985-GR-X.5.1-4]
      *> portable: unverified
      *>---
      *> §1985:X.5.1 GR4 (cite.py --check: OK): Linkage items may be
      *> referenced within the Procedure Division "if, and only if"
      *> they meet the rule's legs; §2023:13.7.3 SR4 is the same rule.
      *> L2 is in no leg (it is no USING operand, no subordinate of
      *> one, no redefinition or renaming of one), and a data-name
      *> written as a subscript is a reference within the Procedure
      *> Division, so the program is refused with COBOL2746 as `DISPLAY
      *> L2-N` is (kb/Work PB5846). The control, pb5846-linkage-using-
      *> operand-position, names L2 in USING and is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           CALL "PB5846S" USING W-T.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
           DISPLAY L1-E (L2-N).
           EXIT PROGRAM.
       END PROGRAM PB5846S.
       END PROGRAM PB5846A.
      *>--- test
      *> id: pb5846-linkage-using-operand-position
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *>---
      *> The control of pb5846-linkage-subscript-not-referenceable and
      *> pb5846-linkage-refmod-not-referenceable: L2 is an operand of
      *> the USING phrase (§1985:X.5.1 GR4 leg a), so its item is legal
      *> as a subscript and as a reference-modification position. W-G
      *> holds "ABC" and 2, so L1-E (L2-N) is the second occurrence,
      *> "B", and L1 (L2-N:1) is the second character, "B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       01 W-G.
          05 W-N PIC 9.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           MOVE 2 TO W-N.
           CALL "PB5846CS" USING W-T W-G.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1 L2.
       P1.
           DISPLAY "SUB " L1-E (L2-N).
           DISPLAY "REF " L1 (L2-N:1).
           EXIT PROGRAM.
       END PROGRAM PB5846CS.
       END PROGRAM PB5846C.
      *>--- test
      *> id: pb5876-linkage-odo-object-not-referenceable
      *> rules: [1985-GR-X.5.1-4]
      *> portable: unverified
      *>---
      *> §1985:X.5.1 GR4: Linkage items may be "referenced within the
      *> Procedure Division of that program if, and only if," they meet
      *> the rule's legs. §1985:IV.4.4.1: a reference may be implicit,
      *> and "Such an implicit reference occurs if and only if the data
      *> item contributes to the execution of the statement." LN, the
      *> OCCURS DEPENDING ON object of L1's table, fixes the length of
      *> L1, so DISPLAY L1 references LN; LN's record L2 is no USING
      *> operand, so the program is refused with COBOL2746 (kb/Work
      *> PB5876). It used to compile and display L1 as empty, LN read
      *> from storage the caller never passed. The control,
      *> pb5876-linkage-odo-object-using-operand, names L2 in USING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1.
          05 W1E PIC X OCCURS 5 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "AAAAA" TO W1.
           CALL "PB5876S" USING W1.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1E PIC X OCCURS 1 TO 5 DEPENDING ON LN.
       01 L2.
          05 LN PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
           DISPLAY "S L1=" L1.
           EXIT PROGRAM.
       END PROGRAM PB5876S.
       END PROGRAM PB5876A.
      *>--- test
      *> id: pb5876-linkage-odo-object-using-operand
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *>---
      *> The control of pb5876-linkage-odo-object-not-referenceable:
      *> L2, the record of L1's OCCURS DEPENDING ON object LN, is an
      *> operand of the USING phrase, so §1985:X.5.1 GR4 a admits LN and
      *> DISPLAY L1 is legal. The caller passes LN = 3, so L1 is its
      *> first three characters (§1985:VI.5.8.4 GR2 b, the number of
      *> occurrences is the value of data-name-1): "S L1=ABC".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1.
          05 W1E PIC X OCCURS 5 TIMES.
       01 W2.
          05 W2N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABCDE" TO W1.
           CALL "PB5876T" USING W1 W2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1E PIC X OCCURS 1 TO 5 DEPENDING ON LN.
       01 L2.
          05 LN PIC 9.
       PROCEDURE DIVISION USING L1 L2.
       P1.
           DISPLAY "S L1=" L1.
           EXIT PROGRAM.
       END PROGRAM PB5876T.
       END PROGRAM PB5876B.
      *>--- test
      *> id: pb7006-debugging-linkage-not-referenceable
      *> rules: [1985-GR-X.5.1-4]
      *> portable: unverified
      *>---
      *> kb/Work PB7006. §1985:X.5.1 GR4 (cite.py --check: OK): Linkage
      *> items may be referenced within the Procedure Division "if, and
      *> only if" they meet the rule's legs. L2 is in none (it is no
      *> USING operand, no subordinate of one, no redefinition or
      *> renaming of one), and the name of identifier-1 of USE FOR
      *> DEBUGGING is written in a Procedure Division statement, an
      *> explicit reference (§1985:IV.4.4.1, cite.py --check: OK): the
      *> program is refused with COBOL2746.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X-1 WITH DEBUGGING MODE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(4).
       01  L2 PIC X(4).
       PROCEDURE DIVISION USING L1.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF L2.
       D1P.
           DISPLAY "DBG".
       END DECLARATIVES.
       P1 SECTION.
       P1P.
           MOVE "ABCD" TO L1.
           EXIT PROGRAM.
      *>--- test
      *> id: pb7006-file-status-linkage-using-operand
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> The control of pb7006-file-status-linkage-not-referenceable:
      *> LFS is an operand of the USING phrase (§1985:X.5.1 GR4 leg a),
      *> so OPEN, WRITE and CLOSE of F1 may update it. Each succeeds
      *> and updates LFS with the I-O status 00 (§1985:VII.2.5.4 GR1):
      *> the callee reads "00" after OPEN and after WRITE, and the
      *> caller's W-ST reads "00" after the call.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(4) VALUE "ABCD".
       01  W-ST PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       P0.
           CALL "PB7006S" USING W-REC W-ST.
           DISPLAY "STATUS " W-ST.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7006P.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS LFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1R PIC X(4).
       LINKAGE SECTION.
       01  L1 PIC X(4).
       01  LFS PIC XX.
       PROCEDURE DIVISION USING L1 LFS.
       P1.
           OPEN OUTPUT F1.
           DISPLAY "OPEN " LFS.
           MOVE L1 TO F1R.
           WRITE F1R.
           DISPLAY "WRITE " LFS.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB7006S.
       END PROGRAM PB7006P.
