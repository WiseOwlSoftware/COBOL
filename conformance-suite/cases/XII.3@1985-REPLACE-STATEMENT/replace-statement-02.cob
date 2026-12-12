      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XII_3_4-2
      *> rules: [1985-GR-XII.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR2 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-A PIC X(3) VALUE "AAA".
       01  MSG-B PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       P1.
           REPLACE ==MSG-A== BY ==MSG-B==.
           DISPLAY MSG-A.
           REPLACE OFF.
           DISPLAY MSG-A.
           EXIT PROGRAM.
       END PROGRAM REPTEST.
      *>--- test
      *> id: 1985-GR-XII_3_4-3
      *> rules: [1985-GR-XII.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR3 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  VAL PIC X(8) VALUE "ORIGINAL".
       PROCEDURE DIVISION.
       P1.
           REPLACE ==VAL== BY =="REPLACED"==.
           DISPLAY VAL.
           REPLACE OFF.
           DISPLAY VAL.
           EXIT PROGRAM.
       END PROGRAM REPTST.
      *>--- test
      *> id: pb5277-replace-scope-ended
      *> rules: [1985-GR-XII.3.4-3]
      *> portable: unverified
      *>---
      *> §1985:XII.3.4 GR3 (cite.py --check: OK): the REPLACE statement of SC34C
      *> is in effect "until ... the end of the separately compiled program", so
      *> TAG in SC34D, a separately compiled program, is no longer replaced and
      *> names no data item: refused at 85. From 2002 the scope is the compilation
      *> group and the program is legal (pb5277_replace_scope_compilation_group).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC34C.
       REPLACE ==TAG== BY =="A"==.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY TAG.
           CALL "SC34D".
           STOP RUN.
       END PROGRAM SC34C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC34D.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY TAG.
           EXIT PROGRAM.
       END PROGRAM SC34D.
      *>--- test
      *> id: pb5277-replace-scope-separately-compiled
      *> rules: [1985-GR-XII.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR3 (cite.py --check: OK): "A given occurrence of the
      *> REPLACE statement is in effect from the point at which it is specified
      *> until the next occurrence of the statement or the end of the separately
      *> compiled program". SC34A holds the REPLACE, and SC34N is CONTAINED in
      *> SC34A, so it is inside the separately compiled program and is replaced
      *> too: REPLACED twice. SC34B is a separately compiled program of the same
      *> source, where the REPLACE has ended, so its own data item TAG stays a
      *> data item and displays OWN-TG. Why each leg can fail: a scope that runs
      *> to the end of the compilation group (the 2002 rule) turns SC34B's TAG
      *> into a literal and refuses its data description; a scope cut at every
      *> END PROGRAM header would leave SC34N unreplaced. (kb/Work PB5277)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC34A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==TAG== BY =="REPLACED"==.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY TAG.
           CALL "SC34N".
           CALL "SC34B".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC34N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY TAG.
           EXIT PROGRAM.
       END PROGRAM SC34N.
       END PROGRAM SC34A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC34B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAG PIC X(6) VALUE "OWN-TG".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY TAG.
           EXIT PROGRAM.
       END PROGRAM SC34B.
      *>--- test
      *> id: g85_f28_03
      *> rules: [1985-GR-XII.3.4-4]
      *> accept: [85]
      *> files: [G85F28CA.cpy]
      *>---
      *> §1985:XII.3.4 GR4 - REPLACE statements are processed after the
      *> COPY statements. cite.py --check "§1985:XII.3.4 GR4" "Any
      *> REPLACE statements contained in a source program are processed
      *> after the processing of any COPY statements" -> OK.
      *> Library text G85F28CA is one line: DISPLAY CPWORD.
      *> DERIVED: COPY first (§1985:XII.2.4 GR3 -> OK) gives
      *>   COPY G85F28CA.            -> DISPLAY CPWORD.
      *>   COPY G85F28CA REPLACING CPWORD BY MIDWORD -> DISPLAY MIDWORD.
      *> and the REPLACE then acts on that text (§1985:XII.3.4 GR1):
      *>   CPWORD  -> "COPY-TEXT-REPLACED"
      *>   MIDWORD -> "AFTER-COPY-REPLACING"
      *> Lines: COPY-TEXT-REPLACED then AFTER-COPY-REPLACING. REPLACE
      *> applied first would rewrite the second COPY's operand CPWORD, so
      *> its REPLACING would match nothing and line 2 would repeat line 1;
      *> REPLACE not reaching library text leaves CPWORD undefined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2803.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==CPWORD== BY =="COPY-TEXT-REPLACED"==
                   ==MIDWORD== BY =="AFTER-COPY-REPLACING"==.
           COPY G85F28CA.
           COPY G85F28CA REPLACING ==CPWORD== BY ==MIDWORD==.
           EXIT PROGRAM.
       END PROGRAM G85F2803.
      *>--- test
      *> id: 1985-GR-XII_3_4-5
      *> rules: [1985-GR-XII.3.4-5]
      *> portable: unverified
      *>---
      *> §1985:XII.3.4 GR5 (THE REPLACE STATEMENT). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2574 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL85.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
           REPLACE ==XREP== BY ==REPLACE==.
       MAIN-PARA.
           XREP ==A== BY ==B==.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XII_3_4-6
      *> rules: [1985-GR-XII.3.4-6]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR6 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RPLCMP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  W-A PIC 9 VALUE 0.
000600     REPLACE ==ADD 1 TO W-A== BY ==ADD 5 TO W-A==.
       01  W-A-E PIC Z9.
000700 PROCEDURE DIVISION.
000800 P1.
000900     ADD 1;   TO    W-A.
           MOVE W-A TO W-A-E
001000     DISPLAY W-A-E.
001100     EXIT PROGRAM.
       END PROGRAM RPLCMP.
      *>--- test
      *> id: 1985-GR-XII_3_4-7
      *> rules: [1985-GR-XII.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR7 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
           REPLACE ==DISPLAY "A"== BY ==DISPLAY "B"==.
       MAIN-PARA.
           DISPLAY
      * THIS COMMENT LINE LIES INSIDE THE MATCHED TEXT

           "A".
           EXIT PROGRAM.
       END PROGRAM RPLTEST.
      *>--- test
      *> id: 1985-GR-XII_3_4-8
      *> rules: [1985-GR-XII.3.4-8]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR8 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REPDBG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  X PIC 9 VALUE 0.
       01  X-E PIC Z9.
000600 PROCEDURE DIVISION.
000700     REPLACE ==MOVE 1
000800D        TO X== BY ==MOVE 2 TO X==.
000900 P1.
001000     MOVE 1 TO X.
           MOVE X TO X-E
001100     DISPLAY X-E.
001200     EXIT PROGRAM.
       END PROGRAM REPDBG.
      *>--- test
      *> id: 1985-SR-XII_3_3-1
      *> rules: [1985-SR-XII.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:XII.3.3 SR1 (cite.py --check: OK): "A REPLACE statement may occur
      *> anywhere in the source program where a character-string may occur. It
      *> must be preceded by a separator period except when it is the first
      *> statement in a separately compiled program." Every REPLACE below is
      *> either the first statement of its program or follows the separator
      *> period of END PROGRAM, so the program is legal. Why it can fail: a
      *> compiler that reads a REPLACE only after a period would refuse the
      *> first statement of the file. Expected output derived from XII.3.4 GR1:
      *> each AAA is replaced by the literal its REPLACE names, ONE then TWO.
      *> The refused twin is pb5085-replace-not-after-period.
       REPLACE ==AAA== BY =="ONE"==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R331A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY AAA.
           CALL "R331B".
           EXIT PROGRAM.
       END PROGRAM R331A.
       REPLACE ==AAA== BY =="TWO"==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R331B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY AAA.
           EXIT PROGRAM.
       END PROGRAM R331B.
      *>--- test
      *> id: pb5085-replace-not-after-period
      *> rules: [1985-SR-XII.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:XII.3.3 SR1 (cite.py --check: OK): a REPLACE statement "must be
      *> preceded by a separator period except when it is the first statement in
      *> a separately compiled program". Here it follows the literal "A" and a
      *> space, and it is not the program's first statement: refused at 85
      *> (COBOL0900, the introduction gate of the 2002 relaxation, constructs row
      *> replace-anywhere-2002). The 2002 text allows it: pb1358_replace_anywhere
      *> (kb/Work PB5085).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5085RP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A" REPLACE ==XX== BY =="B"==.
           STOP RUN.
      *>--- test
      *> id: pb5422-replace-library-text-after-period
      *> rules: [1985-SR-XII.3.3-1]
      *> accept: [85]
      *> files: [PB5422LB.cpy]
      *>---
      *> §1985:XII.3.3 SR1 (cite.py --check: OK): a REPLACE statement "must be
      *> preceded by a separator period except when it is the first statement in
      *> a separately compiled program". PB5422LB begins with a REPLACE, and the
      *> COPY statement that brings it follows the separator period after
      *> DISPLAY "X", so the REPLACE follows that period too. The second
      *> REPLACE stands on a debugging line after the period that ends
      *> DISPLAY "Y", and the line's indicator is no text between them. Expected output from XII.3.4 GR1: X, LIB, Y, then BB
      *> replaced by "DBG" (the program declares WITH DEBUGGING MODE). The
      *> refused twin is pb5422-replace-library-text-not-after-period
      *> (kb/Work PB5422).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5422A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "X". COPY PB5422LB.
           DISPLAY AAA.
           DISPLAY "Y".
      D    REPLACE ==BB== BY =="DBG"==.
           DISPLAY BB.
           EXIT PROGRAM.
       END PROGRAM PB5422A.
