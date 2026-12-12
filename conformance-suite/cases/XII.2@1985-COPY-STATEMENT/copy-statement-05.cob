      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XII_2_4-6
      *> rules: [1985-GR-XII.2.4-6]
      *> accept: [85]
      *> files: [LB46.cpy]
      *>---
      *> §1985:XII.2.4 GR6 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COPY LB46 REPLACING ==MOVE 1
      *    PSEUDO-TEXT COMMENT

               TO WS-X== BY ==MOVE 2 TO WS-X==.
           MOVE WS-X TO WS-X-E
           DISPLAY WS-X-E.
           EXIT PROGRAM.
       END PROGRAM CPYTST.
      *>--- test
      *> id: 1985-GR-XII_2_4-7
      *> rules: [1985-GR-XII.2.4-7]
      *> accept: [85]
      *> files: [g7dbg.cpy, g7lib.cpy]
      *>---
      *> §1985:XII.2.4 GR7 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted); run with its library texts (drafts-85n,
      *> kb/Work PB5067) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 0.
       01  WS-B PIC 9 VALUE 0.
       01  WS-C PIC 9 VALUE 0.
       01  WS-D PIC 9 VALUE 0.
       01  WS-E PIC 9 VALUE 0.
       01  WS-F PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       01  WS-C-E PIC X.
       01  WS-D-E PIC X.
       01  WS-E-E PIC X.
       01  WS-F-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY g7lib REPLACING
               ==WS-A MOVE 1 TO WS-B MOVE== BY ==WS-D MOVE==
               ==MOVE 1
      D             TO
                    WS-E== BY ==MOVE 1 TO WS-F==.
           MOVE WS-A TO WS-A-E
           MOVE WS-B TO WS-B-E
           MOVE WS-C TO WS-C-E
           DISPLAY "A=" WS-A-E " B=" WS-B-E " C=" WS-C-E.
           MOVE WS-D TO WS-D-E
           MOVE WS-E TO WS-E-E
           MOVE WS-F TO WS-F-E
           DISPLAY "D=" WS-D-E " E=" WS-E-E " F=" WS-F-E.
           CALL "G7CDBG".
           EXIT PROGRAM.
       END PROGRAM G7C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7CDBG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       OBJECT-COMPUTER. X.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY g7dbg REPLACING ==TAG-1== BY =="REPLACED"==.
       G7-EXIT.
           EXIT PROGRAM.
       END PROGRAM G7CDBG.
      *>--- test
      *> id: pb5472-copy-debugging-line-replacement-needed
      *> rules: [1985-GR-XII.2.4-7]
      *> files: [PB5472LC.cpy]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3 (cite.py --check: OK): "The content of a debugging line
      *> must be such that a syntactically correct program is formed with or
      *> without the debugging lines being considered as comment lines." The
      *> debugging line of pseudo-text-2 replaces the operand of MOVE, so the
      *> program without it is MOVE TO QQ, which is not correct: COBOL7061 at
      *> --std 85, the control of pb5472-copy-debugging-line-replaces-mid-line
      *> (kb/Work PB5472).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5472B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1 WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  QQ PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB5472LC REPLACING ==XX== BY ==
      D        QQ==.
           STOP RUN.
      *>--- test
      *> id: pb5472-copy-debugging-line-replaces-mid-line
      *> rules: [1985-GR-XII.2.4-7]
      *> accept: [85]
      *> files: [PB5472LB.cpy]
      *>---
      *> §1985:XII.2.4 GR7 (cite.py --check: OK): "Debugging lines are permitted
      *> within library text and pseudo-text". The pseudo-text-2 of the COPY
      *> statement is a debugging line that replaces XX, a word in the MIDDLE of
      *> the library line DISPLAY "[" XX "]". Only the replacement is on a
      *> debugging line, so the program is correct with and without it
      *> (§1985:VI.7.3, checked after all COPY statements are processed): with the
      *> mode on, the unit DISPLAYs [Q]. Why it can fail: the debugging-line
      *> check hides the library text ahead of the replacement with it and
      *> refuses a correct program as COBOL7061 (kb/Work PB5472).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5472A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1 WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  QQ PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB5472LB REPLACING ==XX== BY ==
      D        QQ==.
           EXIT PROGRAM.
       END PROGRAM PB5472A.
      *>--- test
      *> id: 1985-GR-XII_2_4-9
      *> rules: [1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [CPYLIB.cpy]
      *>---
      *> §1985:XII.2.4 GR9 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYAREA.
000600 ENVIRONMENT DIVISION.
000700 DATA DIVISION.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     PERFORM PARA-A.
001100     EXIT PROGRAM.
001200     COPY CPYLIB.
       END PROGRAM CPYAREA.
      *>--- test
      *> id: pb5313-copy-pseudo-text-area-b
      *> rules: [1985-GR-XII.2.4-9]
      *> files: [PB5313LA.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.4 GR9 (cite.py --check: OK): "Each text word in
      *> pseudo-text-2 that is to be placed into the resultant program
      *> begins in the same area of the resultant program as it appears in
      *> pseudo-text-2". The library word XX begins in area A, but the
      *> paragraph header P-1 that replaces it is written in area B of
      *> pseudo-text-2, so the resultant program holds a paragraph header in
      *> area B: refused at 85 (COBOL3734, the introduction gate of the 2002
      *> removal of the areas; kb/Work PB5313). The accepted twin is
      *> pb5313-copy-pseudo-text-area-a.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5313B.
       PROCEDURE DIVISION.
       P0.
           PERFORM P-1.
           STOP RUN.
           COPY PB5313LA REPLACING ==XX== BY ==P-1==.
      *>--- test
      *> id: pb5382-copy-debugging-introduced-lines
      *> rules: [1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [PB5382LB.cpy]
      *>---
      *> §1985:XII.2.4 GR9 (cite.py --check: OK): "When a text word specified in
      *> the BY phrase is introduced, it appears on a debugging line if the first
      *> library text word being replaced is specified on a debugging line",
      *> and otherwise "only those text words that are specified on debugging
      *> lines where the debugging line is within pseudo-text-2 appear on
      *> debugging lines". XSTMT stands on a debugging line of PB5382LB, so both
      *> ADD lines are debugging lines, comments without WITH DEBUGGING MODE:
      *> WS-N stays 1. YSTMT stands on a source line, so DISPLAY "ONE" is
      *> source and the debugging line of pseudo-text-2 stays one (TWO is not
      *> displayed), while the text after YSTMT keeps its own source line
      *> (THREE). Why it can fail: the carrier line alone decides (prints 3), or
      *> the text after the replacement joins the debugging line (no THREE)
      *> (kb/Work PB5382).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB5382LB REPLACING ==XSTMT== BY ==ADD 1 TO WS-N
           ADD 2 TO WS-N==
                                   ==YSTMT== BY ==DISPLAY "ONE"
      D    DISPLAY "TWO"==.
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           EXIT PROGRAM.
       END PROGRAM PB5382C.
      *>--- test
      *> id: pb5382-copy-literal-on-debugging-line
      *> rules: [1985-GR-XII.2.4-9]
      *> files: [PB5382LL.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.4 GR9 (cite.py --check: OK): "If replacement requires that
      *> the continued literal be continued on a debugging line, the program is
      *> in error." XLIT stands on a debugging line of PB5382LL, and the
      *> 80-character literal of pseudo-text-2 does not fit the 61 character
      *> positions of area B: refused at 85 (COBOL7039) (kb/Work PB5382).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB5382LL REPLACING ==XLIT== BY
           =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBBBBBBBBBBBBBBBBBBB"==.
           STOP RUN.
      *>--- test
      *> id: pb5313-copy-pseudo-text-area-a
      *> rules: [1985-GR-XII.2.4-9, 1985-GR-XII.2.4-10]
      *> accept: [85]
      *> files: [PB5313LB.cpy, PB5313LC.cpy]
      *>---
      *> §1985:XII.2.4 GR9 (cite.py --check: OK): "Each text word in
      *> pseudo-text-2 that is to be placed into the resultant program
      *> begins in the same area of the resultant program as it appears in
      *> pseudo-text-2", and GR10 places the words "according to the rules
      *> for reference format". The library words XX and YY begin in area B;
      *> the paragraph headers that replace them begin in area A of
      *> pseudo-text-2 - P-1 on a line of its own, P-2 after the opening
      *> delimiter in area A - so each begins its resultant line in area A
      *> and the program is legal at 85 (kb/Work PB5313). Expected output:
      *> PERFORM P-1 displays IN Q, PERFORM P-2 displays IN R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5313C.
       PROCEDURE DIVISION.
       P0.
           PERFORM P-1.
           PERFORM P-2.
           EXIT PROGRAM.
       P-0.
           COPY PB5313LB REPLACING ==XX== BY ==DISPLAY "P0".
       P-1==.
           COPY PB5313LC REPLACING ==YY== BY
       ==P-2.==.
       END PROGRAM PB5313C.
      *>--- test
      *> id: 1985-SR-XII_2_3-1
      *> rules: [1985-SR-XII.2.3-1]
      *> accept: [85]
      *> files: [MSGTXT.cpy]
      *>---
      *> §1985:XII.2.3 SR1 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYUNQ.
000300*    ASSUMES ONE COBOL LIBRARY IS AVAILABLE. IT HOLDS EXACTLY ONE
000400*    TEXT NAMED MSGTXT, WHOSE ENTIRE CONTENT IS THE LINE:
000500*               DISPLAY "COPIED TEXT"
000600 ENVIRONMENT DIVISION.
000700 DATA DIVISION.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     COPY MSGTXT.
001100     EXIT PROGRAM.
       END PROGRAM CPYUNQ.
      *>--- test
      *> id: 1985-SR-XII_2_3-10
      *> rules: [1985-SR-XII.2.3-10]
      *> accept: [85]
      *>---
      *> §1985:XII.2.3 SR10 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the audit's draft, confirmed; run with
      *> its library texts (drafts-85n, kb/Work PB5067) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYCMT.
       AUTHOR. COPY NOSUCHTEXT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COPY TREATED AS COMMENT".
           EXIT PROGRAM.
       END PROGRAM CPYCMT.
      *>--- test
      *> id: 1985-SR-XII_2_3-2
      *> rules: [1985-SR-XII.2.3-2]
      *> files: [PDTEXT.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.3 SR2 (THE COPY STATEMENT). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2449 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected); run with its library
      *> texts (drafts-85n, kb/Work PB5067) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PDTEXT DISPLAY "COPY OK".
           STOP RUN.
