      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1359_floating_continuation_fixed
      *> rules: [GR-6.1-1, SR-6.2.3.2-4, SR-6.3.4-2, SR-6.3.5-2, GR-6.5-4, GR-6.5-8, SR-7.2.3.3-8, SR-7.2.4.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1359 - the FLOATING literal continuation indicator,
      *> fixed form. THE RULES (each run through cite.py --check):
      *> 6.2.3.1: the indicator is a quotation symbol and a hyphen,
      *> 'continuation of a literal when specified in an unterminated
      *> literal with the same quotation symbol in its opening
      *> delimiter'. 6.5 4): 'the end of the program text area is set
      *> to immediately follow the character preceding the continuation
      *> indicator'. 6.5 8): the continuation line's content,
      *> 'beginning with the first character after the initial
      *> quotation symbol, is appended immediately to the right of the
      *> last character in the latest logical line'. 6.3.5: 'Comment
      *> lines and blank lines may be interspersed among lines
      *> containing the parts of a literal'; 'National literals may be
      *> continued only with a floating literal continuation
      *> indicator'. W-A: ABC + DEF = ABCDEF. W-B: an apostrophe
      *> literal with a doubled apostrophe, a comment line and a blank
      *> line between the parts. W-N: a national literal. W-X:
      *> hexadecimal 4142 + 43 = ABC. W-S: the spaces BEFORE the
      *> indicator are literal content. REPLACE: a literal continued
      *> inside pseudo-text (7.2.4.3 8): pseudo-text may be continued
      *> by the rules of reference format).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1359FX.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 W-A PIC X(20) VALUE "ABC"-
000600     "DEF".
000700 01 W-B PIC X(12) VALUE 'IT''S'-
000800*   a comment line between the parts
000900
001000     ' OK'.
001100 01 W-N PIC N(6) VALUE N"AB"-
001200     "CD".
001300 01 W-X PIC X(3) VALUE X"4142"-
001400     "43".
001500 01 W-S PIC X(12) VALUE "AB  "-
001600     "CD".
001700 PROCEDURE DIVISION.
001800     DISPLAY "[" W-A "]".
001900     DISPLAY "[" W-B "]".
002000     IF W-N = N"ABCD" DISPLAY "N-OK".
002100     DISPLAY "[" W-X "]".
002200     DISPLAY "[" W-S "]".
002300     REPLACE ==XX1== BY ==MOVE "HELLO-WO"-
002400         "RLD" TO W-A==.
002500     XX1.
002600     DISPLAY "[" W-A "]".
002700     GOBACK.
       END PROGRAM PB1359FX.
      *>--- test
      *> id: pb1493_floating_comment_fixed
      *> rules: [GR-6.1-2, SR-6.2.3.2-1, SR-6.3.4-1, GR-6.5-2, GR-6.5-3, SR-8.3.2.4.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1493 (+ PB1491 rule 3) - the floating comment
      *>   indicator is recognized in ONE place, the §2023:6.5 logical
      *>   conversion, so no later stage sees comment-text.
      *> THE RULES (each run through cite.py --check):
      *>   §2023:6.2.3.1: *> indicates "a comment line when specified as the
      *>     first character-string in the program-text area" -> OK.
      *>   §2023:6.2.3.2 SR1 "a space is implied immediately following a
      *>     floating comment indicator" -> OK §2023:6.2.3.2 1).
      *>   §2023:6.5 GR3 "If the line contains an inline comment, the inline
      *>     comment is replaced by spaces and processing of that line
      *>     continues." -> OK §2023:6.5 GR3 - on EVERY line, a continuation
      *>     line included.
      *>   §2023:6.3.7.3 "All characters following the floating comment
      *>     indicator up to margin R are comment-text." -> OK.
      *> W-P: a * comment line AND a *> comment line between PIC and
      *>   its character-string (the lexer picture mode never sees
      *>   them). W-L: *> inside a literal is literal content. W-C: a
      *>   continuation line carrying an inline comment (with a quote
      *>   in it) that is itself continued - the period arrives on the
      *>   next continuation line. W-D: *> directly followed by text.
      *> REPLACE: an inline comment between the operands; BY is on the
      *>   next line, so the statement is complete.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1493FX.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500  01 W-P PIC
000600* a fixed comment line between PIC and its string
000700      *> a floating comment line there too
000800      X(4) VALUE "PQRS".
000900  01 W-L PIC X(6) VALUE "A*>B". *> literal content first
001000  01 W-C PIC X(80) VALUE "AB
001100-    "CD" *> an inline comment "with a quote
001200-    .
001300  01 W-D PIC X(3) VALUE 'D'. *>directly followed
001400 PROCEDURE DIVISION.
001500     REPLACE ==ZZZ== *> an inline comment in REPLACE
001600         BY ==W-P==.
001700     DISPLAY "[" ZZZ "]".
001800     DISPLAY "[" W-L "]".
001900     DISPLAY "[" W-C "]".
002000     DISPLAY "[" W-D "]". *> "an unbalanced quote
002100     GOBACK.
       END PROGRAM PB1493FX.
      *>--- test
      *> id: pb1491_continued_literal_logical_line
      *> rules: [GR-6.1-2, SR-6.3.4-1, SR-6.3.5-1, SR-6.3.5-2, GR-6.5-2, GR-6.5-6]
      *> accept: [85]
      *>---
      *> kb/Work PB1491 - fixed-form literal continuation joins the
      *>   LATEST LOGICAL LINE; comment and blank lines interspersed
      *>   among the parts of a literal are logically discarded.
      *> THE RULES (each run through cite.py --check):
      *>   §2023:6.3.5 "Comment lines and blank lines may be interspersed
      *>     among lines containing the parts of a literal." and "the
      *>     next line that is not a comment line or a blank line is the
      *>     continuation line" -> OK §2023:6.3.5 2).
      *>   §2023:6.3.5 "any spaces at the end of the fixed-form continued
      *>     line are part of the literal" -> OK §2023:6.3.5 2).
      *>   §2023:6.5 GR2 "If the line is a comment line or a blank line, that
      *>     line is logically discarded." -> OK §2023:6.5 2).
      *>   §2023:6.5 GR6a "... is appended immediately to the right of the
      *>     last character in the latest logical line of the resultant
      *>     compilation group." -> OK §2023:6.5 GR6a.
      *>   §2023:6.3.6 "A blank line is one that contains only space
      *>     characters between margin C and margin R." -> OK §2023:6.3.6.
      *> DOC-A.1-157: a line shorter than margin R (column 72) is read
      *>   as space-filled to it, so W-B and W-C carry every position
      *>   from the end of their record through column 72.
      *> W-A: across a * comment line and a / comment line whose text
      *>   holds unbalanced quotation symbols (the literal fills
      *>   exactly to column 72, so only the join is under test).
      *> W-B: across an EMPTY line and a sequence-number-only line.
      *>   Before PB1491 this CRASHED the compiler (origin tracking).
      *> W-C: a short record continued with nothing between.
      *> W-D: continued TWICE, a comment line before each join.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1491LL.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500  01 W-A PIC X(80) VALUE "ALPHAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
000600* a comment line with a "quote and an 'apostrophe
000700/ a page-eject comment line "
000800-    "OMEGA".
000900  01 W-B PIC X(80) VALUE "BRAVO

000950
001100-    "ZULU".
001200  01 W-C PIC X(80) VALUE "AB
001300-    "CD".
001400  01 W-D PIC X(160) VALUE "D1
001500* first interspersed comment
001600-    "D2
001700* second interspersed comment
001800-    "D3".
001900 PROCEDURE DIVISION.
       PB4305-LEAD.
002000     DISPLAY "[" W-A "]".
002100     DISPLAY "[" W-B "]".
002200     DISPLAY "[" W-C "]".
002300     DISPLAY "[" W-D "]".
002400     EXIT PROGRAM.
       END PROGRAM PB1491LL.
