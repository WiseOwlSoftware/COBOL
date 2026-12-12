      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1354_copy_header_syntax
      *> rules: [FMT-7.2.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB1354 - the COPY statement is parsed in its 7.2.3.2
      *> general-format order: after text-name-1 only the OF/IN phrase,
      *> SUPPRESS [PRINTING], the REPLACING phrase and the separator
      *> period may follow. GARBAGE is none of them, so the statement is
      *> COBOL2449 at every edition. Before the fix a hand scan
      *> skipped every character after the name to the next '.', and
      *> the program compiled silently.
      *> cite.py --check 7.2.3.4 "logically replacing the entire COPY
      *>   statement beginning with the reserved word COPY and ending
      *>   with the separator period, inclusive"            -> OK 6)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1354NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY pb1354nb GARBAGE MORE.
       01 W PIC X VALUE "W".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W.
           STOP RUN.
      *>--- test
      *> id: pb1601-copy-suppress-below-2002
      *> rules: [FMT-7.2.3.2]
      *> files: [PB1601SP.cpy]
      *> portable: unverified
      *>---
      *> The SUPPRESS [ PRINTING ] phrase of the COPY statement (7.2.3.2;
      *> 7.2.3.4 4): "If the SUPPRESS phrase is specified, library text
      *> incorporated as a result of COPY statement processing is not
      *> listed") is a COBOL-2002 introduction (constructs row
      *> copy-suppress-2002, VCR row 7.44; kb/Work PB1601): ANSI
      *> X3.23-1985's COPY has no such phrase. The statement below draws
      *> COBOL0900 at --std 85; the positive twin at 2002 is
      *> pb1354_copy_header_2002.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1601SP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 COPY PB1601SP SUPPRESS PRINTING.
000600 PROCEDURE DIVISION.
000700     DISPLAY W-SP.
000800     STOP RUN.
      *>--- test
      *> id: pb1670-replacing-partial-word-below-2002
      *> rules: [FMT-7.2.3.2, FMT-7.2.4.2]
      *> files: [PB1670NB.cpy]
      *> portable: unverified
      *>---
      *> The LEADING / TRAILING partial-word phrases of COPY REPLACING
      *> (7.2.3.2) and REPLACE (7.2.4.2) are a COBOL-2002 introduction
      *> (constructs row replacing-partial-word-2002, VCR row 7.33;
      *> kb/Work PB1670): ANSI X3.23-1985 admits pseudo-text, identifier,
      *> literal and word operands only. Each of the two statements
      *> below draws COBOL0900 at --std 85.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1670N.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 COPY PB1670NB REPLACING LEADING ==PFX-== BY ==C1-==.
000600 REPLACE TRAILING ==-R== BY ==-E==.
000700 01 BETA-R PIC X(2) VALUE "RB".
000800 PROCEDURE DIVISION.
000900     DISPLAY C1-ONE BETA-E.
001000     STOP RUN.
      *>--- test
      *> id: pb1601-copy-literal-name-below-2002
      *> rules: [FMT-7.2.3.2, SR-7.2.3.3-4, SR-7.2.3.3-5]
      *> files: [PB1601LN.cpy]
      *> portable: unverified
      *>---
      *> A COPY statement naming its library text by LITERAL (7.2.3.2:
      *> COPY { text-name-1 | literal-1 } [ { OF | IN } { library-name-1
      *> | literal-2 } ]) is a COBOL-2002 introduction (constructs row
      *> copy-literal-name-2002, VCR row 7.44; kb/Work PB1601): ANSI
      *> X3.23-1985's COPY names its text by a user-defined word only.
      *> The statement below draws COBOL0900 at --std 85; the positive
      *> twin at 2002 is pb1355_library_text_literal.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1601LN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 COPY "PB1601LN".
000600 PROCEDURE DIVISION.
000700     DISPLAY W-LN.
000800     STOP RUN.
      *>--- test
      *> id: copy-library-text
      *> rules: [GR-7.2.3.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *> files: [CSCOPY01.cpy]
      *>---
      *> ISO 7.2.3.4 GR 1: "Text-name-1 or literal-1 identifies the
      *> library text to be processed by the COPY statement." The text
      *> named CSCOPY01, declared beside this test, describes W-GREETING
      *> with its VALUE; displaying it shows the library text was
      *> processed. Locating library text is the implementor's (GR 3),
      *> so the adapter supplies the test's directory as the library.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSCOPYL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CSCOPY01.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "W-GREETING=" W-GREETING
           EXIT PROGRAM.
       END PROGRAM CSCOPYL.
      *>--- test
      *> id: gl2m2_copy_resultant_spacing_85
      *> rules: [GR-7.2.3.4-11]
      *> accept: [85]
      *> files: [gl2m2sp.cpy]
      *>---
      *> ISO §2023:7.2.3.4 GR11 - COPY REPLACING adds no space between
      *>   text-words that had none: the 85 TWIN of
      *>   2023/gl2m2_copy_resultant_spacing, pseudo-text leg only
      *>   (no LEADING, no TRAILING, no FUNCTION).
      *> Rule: "The resultant text after replacement shall be in
      *>   logical free-form reference format. When copying text-words
      *>   into the resultant text, additional spaces may be introduced
      *>   only between text-words where there already exists a space
      *>   or at the end of a source line."
      *>   cite.py --check 7.2.3.4 "The resultant text after
      *>     replacement shall be in logical free-form reference
      *>     format. ..." -> OK  §2023:7.2.3.4 GR11  (General rules)
      *> Supporting rules (each run through cite.py --check):
      *>   §2023:7.2.2.5 GR1 the left and right parenthesis "are treated as
      *>     separators" during text manipulation -> OK: in the
      *>     library text X(L1G2N) the word L1G2N is its own
      *>     text-word, so ==L1G2N== matches it (§2023:7.2.3.4 GR9).
      *>   §2023:8.3.5 SR1 "The COBOL character space is a separator." -> OK;
      *>   §2023:8.3.1 "A character-string is delimited by separators."
      *>     -> OK.
      *> WHY IT CAN FAIL: the library text gl2m2sp.cpy (a byte copy of
      *>   the 2023 one) holds no space between "(" / ")" and L1G2N.
      *>   GR11 therefore forbids a space there in the resultant text.
      *>   A space inserted next to the replacement "3" would end the
      *>   picture character-string at "X(" / "9(", which is not a
      *>   valid picture, and the program would not compile.
      *> Resultant text GR11 + GR9 require (the two items used):
      *>   01 L1G2-A PIC X(3).
      *>   01 L1G2-B PIC 9(3)V9(3).
      *>   (PFX-NAME and CNT-SFX are copied unchanged and unused.)
      *> DERIVATION of every .out line:
      *>   A=[ABC]   "ABCDEFG" moved to X(3) keeps the leftmost 3
      *>             characters.
      *>   B=123.456 123.456 moved to 9(3)V9(3) is stored as the six
      *>             digits 123456 (implied point, no character); the
      *>             numeric-edited item 999.999 shows them with the point
      *>             (kb/Work PB6844: a DISPLAY of the unedited item is the
      *>             implementor's, §1985:VI.6.10.4 GR1).
      *> 85 dir: GR11 and pseudo-text REPLACING are COBOL-85; the
      *>   LEADING / TRAILING legs stay in the 2023 golden only, since
      *>   their introducing edition is not derivable from specs/.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G2M1E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY gl2m2sp REPLACING ==L1G2N== BY ==3==.
       01 L1G2-E PIC 999.999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEFG" TO L1G2-A
           DISPLAY "A=[" L1G2-A "]"
           MOVE 123.456 TO L1G2-B
           MOVE L1G2-B TO L1G2-E
           DISPLAY "B=" L1G2-E
           EXIT PROGRAM.
       END PROGRAM L1G2M1E.
      *>--- test
      *> id: pb5126_nested_copy_two_levels
      *> rules: [GR-7.2.3.4-7]
      *> accept: [2002, 2014, 2023]
      *> files: [PB5126O2.cpy, PB5126I2.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR14 (cite.py --check: OK): "If the REPLACING phrase is not
      *> specified, the library text may contain a COPY statement that does not
      *> include a REPLACING phrase." The library text PB5126O2 displays OUTER
      *> and copies PB5126I2, which displays INNER, so the text is START, OUTER,
      *> INNER, END from 2002 on. COBOL-85 refuses the nesting:
      *> 1985-GR-XII_2_4-12 (kb/Work PB5126).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5126N2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY PB5126O2.
           DISPLAY "END".
           GOBACK.
       END PROGRAM PB5126N2.
      *>--- test
      *> id: pb1352_directive_lines_not_replaced
      *> rules: [GR-7.2.3.4-8, GR-7.2.3.4-9, GR-7.2.4.4-8, GR-7.3.4-1, GR-7.3.4-2, GR-7.3.16.4-1, GR-7.3.19.4-1]
      *> accept: [2002]
      *> files: [pb1352c.cpy, pb1352d.cpy, pb1352a.cpy, pb1352b.cpy]
      *> portable: unverified
      *>---
      *> kb/Work PB1352 - a compiler directive line is not text for
      *> COPY REPLACING or REPLACE: it is never rewritten, it is a
      *> single space for matching, and it is never scanned for COPY.
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   7.3.4 1) "A compiler directive line is not affected by the
      *>     replacing action of a COPY statement or a REPLACE
      *>     statement"                                    -> OK 1)
      *>   7.2.3.4 9) c) 5. / 7.2.4.4 8) c) 5. "Each occurrence of a
      *>     compiler directive line is treated as a single space"
      *>                                                   -> OK
      *>   7.3.16.4 1) "Any text words in text-1 or text-2 that do
      *>     not form a compiler directive line are subject to the
      *>     matching and replacing rules"                 -> OK 1)
      *>   7.3.19.4 1) "Comment-text-1 shall serve only as
      *>     documentation"                                -> OK 1)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [VV=1]   pb1352a's own >>DEFINE VV AS 1 is not rewritten by
      *>            REPLACING ==AS 1== BY ==AS 3==, so >>IF VV = 1 is
      *>            true. Replacing the directive prints [ELSE].
      *>   [V-TRUE] REPLACING ==V== BY ==W== leaves pb1352b's >>IF V = 1
      *>            alone; V is 1 (W is 2), so the true branch. A
      *>            rewritten condition prints [V-FALSE].
      *>   [DV]     ==DV-A PIC== matches across pb1352c's >>DEFINE
      *>            line (one space), declaring DV-N; with the line
      *>            read as text-words DV-N is undefined.
      *>   [PG]     the COPY in pb1352d's >>PAGE comment-text is no
      *>            COPY statement, so 7.2.3.4 10) is not violated.
      *>   [W1]     ==SHOW-IT NOW== matches across the >>TURN line,
      *>            and ==CHECKING== BY ==CHEKING== does not touch it
      *>            (a rewritten >>TURN is malformed).
       REPLACE ==SHOW-IT NOW== BY ==DISPLAY "[" W1 "]"==
               ==CHECKING== BY ==CHEKING==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1352DIR02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(2) VALUE "W1".
       COPY pb1352c REPLACING ==DV-A PIC== BY ==DV-N PIC==.
       COPY pb1352d REPLACING ==PG-A== BY ==PG-B==.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>DEFINE W AS 2
       MAIN-PARA.
           COPY pb1352a REPLACING ==AS 1== BY ==AS 3==.
           COPY pb1352b REPLACING ==V== BY ==W==.
           DISPLAY "[" DV-N "]"
           DISPLAY "[" PG-B "]"
           SHOW-IT
       >>TURN EC-ALL CHECKING OFF
           NOW
           GOBACK.
       END PROGRAM PB1352DIR02.
      *>--- test
      *> id: pb6963-partial-word-2-spaced
      *> rules: [GR-7.2.3.4-9, GR-7.2.4.4-8]
      *> accept: [2002, 2014, 2023]
      *> files: [PB6963L3.cpy]
      *>---
      *> kb/Work PB6963 - partial-word-2 written with a separator space
      *> beside each delimiter places no space: it replaces characters
      *> inside the matched text-word. §2023:7.2.3.4 GR9f (cite.py
      *> --check: OK) "the library text-word is placed into the
      *> resultant text with the matched characters either replaced by
      *> partial-word-2 or deleted when partial-word-2 consists of zero
      *> text-words"; §2023:7.2.4.4 GR8f (cite.py --check: OK) "the
      *> matched characters of that source text-word are either
      *> replaced by partial-word-2". Only pseudo-text-2 places its
      *> separator space (the companion case
      *> pb6963-pseudo-text-2-separator-space-2002).
      *> EXPECTED OUTPUT, DERIVED. The library moves into AA-NAME,
      *> BB-CODE and DD-ZAP, the program into EE-TWO and CC-QQ; each
      *> name exists only as replaced, so a split word fails the
      *> compile and an unreplaced one names no data item:
      *>   COPY LEADING == AA- == BY == XX- ==    AA-NAME -> XX-NAME
      *>   COPY TRAILING == -CODE == BY == -ID == BB-CODE -> BB-ID
      *>   COPY TRAILING == -ZAP == BY == ==      DD-ZAP  -> DD
      *>   REPLACE LEADING == EE- == BY == XX- == EE-TWO  -> XX-TWO
      *>   REPLACE TRAILING == -QQ == BY == -ID == CC-QQ  -> CC-ID
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6963S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XX-NAME  PIC X(5) VALUE SPACES.
       01  BB-ID    PIC X(3) VALUE SPACES.
       01  DD       PIC XX   VALUE SPACES.
       01  XX-TWO   PIC X(5) VALUE SPACES.
       01  CC-ID    PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB6963L3 REPLACING LEADING == AA- == BY == XX- ==
                                   TRAILING == -CODE == BY == -ID ==
                                   TRAILING == -ZAP == BY == ==.
           REPLACE LEADING == EE- == BY == XX- ==
                   TRAILING == -QQ == BY == -ID ==.
           MOVE "WORLD" TO EE-TWO.
           MOVE "CID" TO CC-QQ.
           DISPLAY "[" XX-NAME "]".
           DISPLAY "[" BB-ID "]".
           DISPLAY "[" DD "]".
           DISPLAY "<" XX-TWO ">".
           DISPLAY "<" CC-ID ">".
           GOBACK.
       END PROGRAM PB6963S3.
      *>--- test
      *> id: pb4176-copy-literal-not-closed
      *> rules: [SR-6.3.5-1, FMT-7.2.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4176 - ISO 6.3.5 1): a literal is continued when "A
      *> line terminates within an alphanumeric or boolean literal
      *> without a closing delimiter and the next line that is not a
      *> comment line or a blank line contains a fixed continuation
      *> indicator". The literal-1 of the COPY statement below ends its
      *> line open and the next line carries no indicator, so it is
      *> never continued and never closed. Expected: COBOL5563 naming
      *> the literal as not closed, at every edition (at COBOL-85, where
      *> literal-1 is not yet in the 7.2.3.2 format, COBOL0900 as well).
      *> It fails when the COPY operand scan calls the open literal "not
      *> an alphanumeric literal" (COBOL2450) and then refuses the next
      *> line's STOP as out of place in the statement (COBOL2449).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4176CPY.
       PROCEDURE DIVISION.
           COPY "ABC
           STOP RUN.
      *>--- test
      *> id: pb1353-source-format-in-copy-pseudo-text
      *> rules: [SR-7.2.3.3-10, SR-7.3.3-8]
      *> files: [PB1384CB.cpy]
      *> portable: unverified
      *>---
      *> 7.2.3.3 SR10: 'Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2'. The >>SOURCE FORMAT line below stands inside
      *> pseudo-text-1; logical conversion discards it before COPY reads
      *> its operands, so only the blank it leaves is seen (kb/Work
      *> PB1353). Fixed form.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1353SC.
000300 PROCEDURE DIVISION.
000400     COPY PB1384CB REPLACING ==AA
000500 >>SOURCE FORMAT FIXED
000600         == BY ==BB==.
000700     STOP RUN.
      *>--- test
      *> id: pb1384-directive-within-copy
      *> rules: [SR-7.2.3.3-10, SR-7.3.3-8]
      *> portable: unverified
      *>---
      *> 7.3.3 SR8: 'A compiler directive may be specified anywhere in
      *> a compilation group ... except ... b) within a source text
      *> manipulation statement'. The >>DEFINE below stands between
      *> the COPY keyword and its text-name (kb/Work PB1384).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1384C.
000300 PROCEDURE DIVISION.
000400     COPY
000500 >>DEFINE VV AS 1
000600         PB1384CB.
000700     STOP RUN.
