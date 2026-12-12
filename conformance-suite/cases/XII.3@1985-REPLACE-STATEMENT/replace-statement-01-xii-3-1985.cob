      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XII_3_2
      *> rules: [1985-FMT-XII.3.2]
      *> accept: [85]
      *>---
      *> §1985:XII.3.2 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           REPLACE ==AAA== BY ==WS-A==
                   ==BBB== BY ==WS-B==.
       01  AAA PIC X(3) VALUE "ONE".
       01  BBB PIC X(3) VALUE "TWO".
           REPLACE OFF.
       01  AAA PIC X(3) VALUE "RAW".
       PROCEDURE DIVISION.
       P1.
           DISPLAY WS-A.
           DISPLAY WS-B.
           DISPLAY AAA.
           EXIT PROGRAM.
       END PROGRAM REPL1.
      *>--- test
      *> id: pb5608-replace-text-word-non-cobol-character-refused-85
      *> rules: [1985-FMT-XII.3.2]
      *> portable: unverified
      *>---
      *> §1985:XII.3.2: the operands of REPLACE are pseudo-text, whose
      *> words are text words; §1985:III.2 (3): a text word is "Any
      *> other sequence of contiguous COBOL characters except comment
      *> lines and the word 'COPY', bounded by separators". The operand
      *> below is P, U+00A0 NO-BREAK SPACE, Q. U+00A0 is no COBOL
      *> character and no separator, so P Q is no text word and the
      *> program is refused at 85 (kb/Work PB5608). From 2014 a
      *> text-word takes any character of the compile-time coded set,
      *> and the same operand is one text-word
      *> (pb1543_nbsp_is_a_text_word_character).
       REPLACE ==P Q== BY =="OK"==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608N85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X VALUE "1".
       01 Q PIC X VALUE "2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" P Q "]"
           STOP RUN.
      *>--- test
      *> id: pb5993-replace-literal-operand-cites-1985-85
      *> rules: [1985-FMT-XII.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5993. A refusal at 85. §1985:XII.3.2 (cite.py: OK)
      *> prints Format 1 as REPLACE { ==pseudo-text-1== BY
      *> ==pseudo-text-2== } ..., so a literal operand is no REPLACE
      *> operand (COBOL1641). The refusal cites the 1985 general
      *> format, never §2023:7.2.4.2 or §2023:7.2.4.3 SR7 (the
      *> partial-word rule, a COBOL-2002 construct). A compiler that
      *> accepts a literal operand, or a refusal citing another
      *> edition's clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5993P.
       REPLACE "A" BY "B".
       PROCEDURE DIVISION.
       P-1.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XII_3_4-10
      *> rules: [1985-GR-XII.3.4-10]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR10 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL10.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       REPLACE ==SHOW-IT== BY ==DISPLAY
                   "A  B" "C"==.
       P1.
           SHOW-IT SHOW-IT SHOW-IT SHOW-IT SHOW-IT SHOW-IT SHOW-IT.
           EXIT PROGRAM.
       END PROGRAM REPL10.
      *>--- test
      *> id: pb5313-replace-introduced-line-in-area-a
      *> rules: [1985-GR-XII.3.4-10]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR10 (cite.py --check: OK): text words a REPLACE
      *> inserts "are placed in the source program according to the rules
      *> for reference format", and the program is judged only after the
      *> REPLACE is processed (GR9). Pseudo-text-2 writes the paragraph
      *> header P2 in area A of a line of its own, so the resultant program
      *> holds P2 at the start of a line, in area A: legal at 85. The words
      *> keep the areas they were written in, as §1985:XII.2.4 GR9 says of
      *> COPY's pseudo-text-2 (kb/Work PB5313; the area is that of the
      *> place pseudo-text-2 writes the word, not of the XXX it replaces).
      *> Expected output: P1 displays A and the replacement's B; control
      *> falls into P2, which displays D and C and stops: A, B, D, C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5313R.
       PROCEDURE DIVISION.
           REPLACE ==XXX== BY ==DISPLAY "B".
       P2.
           DISPLAY "D".==.
       P1.
           DISPLAY "A".
           XXX
           DISPLAY "C".
           EXIT PROGRAM.
       END PROGRAM PB5313R.
      *>--- test
      *> id: 1985-GR-XII_3_4-11
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR11 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REPL11.
000300 PROCEDURE DIVISION.
000400     REPLACE ==XLIT== BY
000500     =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
000600-    "BBBBBBBBBBBBBBBBBBBBBB"==.
000700 MAIN-PARA.
000800     DISPLAY XLIT.
000900     EXIT PROGRAM.
       END PROGRAM REPL11.
      *>--- test
      *> id: pb5382-replace-debugging-introduced-lines
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR11 (cite.py --check: OK): "the indicator area of the
      *> introduced lines contains the same character as the line on which the
      *> text being replaced begins". XSTMT is replaced on a debugging line, so
      *> both ADD lines are debugging lines, and without WITH DEBUGGING MODE
      *> they are comments: WS-N stays 1. YSTMT is replaced on a source line,
      *> so its first line is a source line and ONE is displayed. Whether
      *> the line written as a debugging line inside its pseudo-text-2
      *> stays one the 1985 text leaves open: GR11 can be read to give it
      *> the replaced line's indicator (reading P), or, as the same
      *> sentence must be read in COPY beside §1985:XII.2.4 GR9's "only
      *> those text words that are specified on debugging lines where the
      *> debugging line is within pseudo-text-2 appear on debugging lines
      *> in the resultant program", to speak only of the additional lines
      *> (reading Q). CLAUDE.md rule 1's precedence chooses Q, as GnuCOBOL
      *> does (determination D-85-REPLACE-DEBUGGING-LINES), so the line is
      *> a debugging line and, without WITH DEBUGGING MODE, a comment
      *> (§1985:VI.7.3): TWO is not displayed, then THREE, the text after
      *> YSTMT on its own line. Why it can fail: a replacement that hides or
      *> keeps only the text on the carrier line runs ADD 2 (prints 3)
      *> (kb/Work PB5382), and one that takes reading P displays TWO
      *> (kb/Work PB5887).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           REPLACE ==XSTMT== BY ==ADD 1 TO WS-N
           ADD 2 TO WS-N==
                   ==YSTMT== BY ==DISPLAY "ONE"
      D    DISPLAY "TWO"==.
       MAIN-PARA.
      D    XSTMT.
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           YSTMT DISPLAY "THREE".
           EXIT PROGRAM.
       END PROGRAM PB5382R.
      *>--- test
      *> id: pb5382-replace-literal-on-debugging-line
      *> rules: [1985-GR-XII.3.4-11]
      *> portable: unverified
      *>---
      *> §1985:XII.3.4 GR11 (cite.py --check: OK): "If replacement requires the
      *> continued literal to be continued on a debugging line, the program is
      *> in error." The 80-character literal of pseudo-text-2 replaces XLIT on a
      *> debugging line; area B holds 61 character positions, so the literal
      *> would be continued on a debugging line: refused at 85 (COBOL7039). The
      *> same literal on a source line is 1985-GR-XII_3_4-11 (kb/Work PB5382).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           REPLACE ==XLIT== BY
           =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBBBBBBBBBBBBBBBBBBB"==.
       MAIN-PARA.
      D    DISPLAY XLIT.
           STOP RUN.
      *>--- test
      *> id: pb5382-replace-match-crossing-debugging-lines
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR11 decides the indicator of the INTRODUCED lines only
      *> (from the line the replaced text begins on); the text after the
      *> replaced text keeps the indicator of the line the match ENDS on.
      *> Without WITH DEBUGGING MODE a debugging line is a comment.
      *> Match 1 begins on a debugging line and ends on a source line: R1 is
      *> introduced as a debugging line (hidden), DISPLAY "S1" is source and
      *> runs. Match 2 begins on a source line and ends on a debugging line:
      *> R2 is introduced as source and runs, DISPLAY "D1" is a comment. Why
      *> it can fail: an indicator taken from the line the match begins on
      *> hides S1 and runs D1 (kb/Work PB5382).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1.
       DATA DIVISION.
       PROCEDURE DIVISION.
           REPLACE ==XX YY== BY ==DISPLAY "R1"==
                   ==PP QQ== BY ==DISPLAY "R2"==.
       MAIN-PARA.
           DISPLAY "S0".
      D    XX
           YY DISPLAY "S1".
           PP
      D    QQ DISPLAY "D1".
           DISPLAY "S2".
           EXIT PROGRAM.
       END PROGRAM PB5382C.
      *>--- test
      *> id: pb5503-replace-literal-tab-area-a
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *>---
      *> §1985:XII.3.4 GR11 (cite.py --check: OK): "If replacement requires the
      *> continued literal to be continued on a debugging line, the program is
      *> in error." The tab opening the pseudo-text-2 line fills
      *> positions 1-8 (tab stops 1, 9, 17), so ==" puts the literal's quote
      *> at position 11, in area A (positions 8-11), and the 65-position literal
      *> fits the 65 positions area A holds before margin R when it replaces XLIT
      *> on a debugging line: no continuation on a debugging line is needed and
      *> the program runs (kb/Work PB5503: the file's column of the quote counts
      *> the tab as one position, 3, and read it in area B).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5503A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           REPLACE ==XLIT== BY
	=="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AA"==.
       MAIN-PARA.
      D    DISPLAY XLIT.
           EXIT PROGRAM.
       END PROGRAM PB5503A.
      *>--- test
      *> id: pb5503-replace-literal-tab-area-b
      *> rules: [1985-GR-XII.3.4-11]
      *> portable: unverified
      *>---
      *> §1985:XII.3.4 GR11 (cite.py --check: OK): "If replacement requires the
      *> continued literal to be continued on a debugging line, the program is
      *> in error." Here the tab follows ==, so it fills to the tab stop at
      *> position 17: the literal begins at offset 9 of the program-text area, in
      *> area B, which holds 61 positions before margin R; the 64-position
      *> literal replacing XLIT on a debugging line would have to be continued
      *> there: refused at 85 (COBOL7039). The file's own column counts the tab
      *> as one position (offset 2, area A) and let it compile (kb/Work PB5503).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5503B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           REPLACE ==XLIT== BY
       ==	"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAA"==.
       MAIN-PARA.
      D    DISPLAY XLIT.
           STOP RUN.
      *>--- test
      *> id: pb5887-replace-pseudo-text-debugging-line
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *>---
      *> kb/Work PB5887. Whether a line written as a debugging line in
      *> REPLACE pseudo-text-2 stays one the 1985 text leaves open:
      *> "the indicator area of the introduced lines contains the same
      *> character as the line on which the text being replaced begins"
      *> (§1985:XII.3.4 GR11) can be read to make it a source line when
      *> the replaced text begins on one (reading P), or, as the same
      *> sentence must be read in COPY beside §1985:XII.2.4 GR9's "only
      *> those text words that are specified on debugging lines where the
      *> debugging line is within pseudo-text-2 appear on debugging lines
      *> in the resultant program", to speak only of the additional lines
      *> (reading Q); "Debugging lines are permitted in pseudo-text"
      *> (§1985:XII.3.4 GR8) does not choose. CLAUDE.md rule 1's
      *> precedence chooses Q, as GnuCOBOL does (determination
      *> D-85-REPLACE-DEBUGGING-LINES), and "After all COPY and REPLACE
      *> statements have been processed, a debugging line will be
      *> considered to have all the characteristics of a comment line, if
      *> the WITH DEBUGGING MODE clause is not specified" (§1985:VI.7.3).
      *> STMTS and ONLYD are replaced on source lines; the program has no
      *> WITH DEBUGGING MODE, so S1, S2 and S3 are displayed, D1, D2 and
      *> D3 are not, and neither ADD runs (N=1). ONLYD's debugging line
      *> also ends the pseudo-text on its own line. Why it can fail: a
      *> REPLACE that takes reading P displays D1, D2, D3 and N=4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5887R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           REPLACE ==STMTS== BY ==DISPLAY "S1"
      D    DISPLAY "D1"
           DISPLAY "S2"
      D    ADD 1 TO WS-N
           DISPLAY "S3"==
                   ==ONLYD== BY ==
      D    DISPLAY "D2" DISPLAY "D3"
      D    ADD 2 TO WS-N ==.
       M-1.
           STMTS
           ONLYD
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E.
           EXIT PROGRAM.
       END PROGRAM PB5887R.
