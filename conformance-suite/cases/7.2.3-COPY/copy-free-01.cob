*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1670_replacing_partial_word_copy_replace
*> rules: [FMT-7.2.3.2, FMT-7.2.4.2]
*> accept: [2002]
*> files: [pb1670cb.cpy]
*> portable: unverified
*>---
      *> kb/Work PB1670 - the LEADING / TRAILING partial-word phrases of
      *> COPY ... REPLACING (7.2.3.2) and of the format 1 REPLACE
      *> statement (7.2.4.2), at their introducing edition (constructs
      *> row replacing-partial-word-2002: a derived COBOL-2002 edge,
      *> VCR row 7.33). RULES (each run through cite.py --check):
      *>   7.2.3.4 9) b) "When the LEADING phrase is specified,
      *>     partial-word-1 matches the library text only if the
      *>     contiguous sequence of characters that forms partial-word-1
      *>     is equal ... to an equal number of contiguous characters
      *>     starting with the leftmost character position of a library
      *>     text-word"                                       -> OK 9)
      *>   7.2.3.4 9) f) "the library text-word is placed into the
      *>     resultant text with the matched characters either replaced
      *>     by partial-word-2 ..."; "The library text-word immediately
      *>     following the rightmost text-word that participated in the
      *>     match is then considered as the leftmost text-word" -> OK 9)
      *>   7.2.4.4 8) b) the same for the REPLACE statement's source
      *>     text-words                                       -> OK 8)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [ONE]   library word PFX-ONE: the first operand (LEADING
      *>           ==PFX-==) matches its leftmost characters -> C1-ONE.
      *>   [TWO]   TWO-SFX: the first operand does not match, the next
      *>           (TRAILING ==-SFX==) matches the rightmost characters
      *>           -> TWO-C2.
      *>   [THREE] PFX-THREE-SFX: the first operand matches and the text-
      *>           word is consumed, so the TRAILING operand never sees
      *>           it -> C1-THREE-SFX (a rescan would give C1-THREE-C2).
      *>   [RA]    REPLACE: R-ALPHA -> D-ALPHA (LEADING).
      *>   [RB]    REPLACE: BETA-R -> BETA-E (TRAILING).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1670PW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY pb1670cb REPLACING LEADING ==PFX-== BY ==C1-==
                               TRAILING ==-SFX== BY ==-C2==.
       REPLACE LEADING ==R-== BY ==D-==
               TRAILING ==-R== BY ==-E==.
       01 R-ALPHA PIC X(2) VALUE "RA".
       01 BETA-R PIC X(2) VALUE "RB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" C1-ONE "]"
           DISPLAY "[" TWO-C2 "]"
           DISPLAY "[" C1-THREE-SFX "]"
           DISPLAY "[" D-ALPHA "]"
           DISPLAY "[" BETA-E "]"
           GOBACK.
END PROGRAM PB1670PW.
*>--- test
*> id: pb1355-library-text-not-found
*> rules: [GR-7.2.3.4-1, DOC-A.1-40]
*> portable: unverified
*>---
*> ISO §2023:7.2.3.4 GR1 "Text-name-1 or literal-1 identifies the library
*> text to be processed by the COPY statement" and GR2 "Library-name-1
*> names a resource that shall be available to the compiler and shall
*> provide access to the library text" (cite.py --check: OK §2023:7.2.3.4 GR1
*> and 2)). No library text PB1355NONE exists anywhere the default COBOL
*> library looks (DOC-A.1-40), so the COPY is CBL3620 at every edition
*> (kb/Work PB1355). Before, the COPY became a comment with no
*> diagnostic and the program compiled without the copied text.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1355NF.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY PB1355NONE.
01 W PIC X(2) VALUE "OK".
PROCEDURE DIVISION.
    DISPLAY W
    STOP RUN.
*>--- test
*> id: gl2m2_copy_resultant_spacing
*> rules: [GR-7.2.3.4-11]
*> accept: [2023]
*> files: [gl2m2sp.cpy]
*> portable: unverified
*>---
      *> ISO §2023:7.2.3.4 GR11 — COPY REPLACING adds no space between
      *>   text-words that had none (pseudo-text and partial words)
      *> Rule: "The resultant text after replacement shall be in
      *>   logical free-form reference format. When copying text-words
      *>   into the resultant text, additional spaces may be introduced
      *>   only between text-words where there already exists a space
      *>   or at the end of a source line."
      *>   cite.py --check 7.2.3.4 "The resultant text after
      *>     replacement shall be in logical free-form reference
      *>     format. ..." -> OK  §2023:7.2.3.4 GR11  (General rules)
      *> Supporting rules (each run through cite.py --check):
      *>   §2023:7.2.2.5 GR1 "the colon, the right parenthesis, and the left
      *>     parenthesis characters, in any context except within
      *>     alphanumeric or national literals, are treated as
      *>     separators" -> OK: in the library text X(L1G2N) the word
      *>     L1G2N is its own text-word, so ==L1G2N== matches it.
      *>   §2023:7.2.3.4 GR9b LEADING / TRAILING partial-word matching and
      *>     GR9 f) "the library text-word is placed into the resultant
      *>     text with the matched characters either replaced by
      *>     partial-word-2 ..." -> OK (cite.py labels both "9) a)",
      *>     the known sub-item labelling quirk).
      *>   §2023:8.3.5 SR4 "Except when appearing in a picture
      *>     character-string, the COBOL characters right parenthesis
      *>     and left parenthesis are separators." -> OK; §2023:8.3.1 "A
      *>     character-string is delimited by separators." -> OK; §2023:8.3.5
      *>     1) "The COBOL character space is a separator." -> OK.
      *> WHY EACH LEG CAN FAIL: the library text gl2m2sp.cpy holds no
      *>   space between "(" / ")" and L1G2N, nor inside PFX-NAME /
      *>   CNT-SFX. GR11 therefore forbids a space there in the
      *>   resultant text. A space inserted around the replacement "3"
      *>   would end the picture character-string at "X(" (a space is a
      *>   separator, 8.3.5 1)), which is not a valid picture; a space
      *>   inserted at a partial-word boundary would split L1G2P-NAME or
      *>   CNT-L1G2S into two words, so the references below would name
      *>   nothing. Either way the program would not compile.
      *> Resultant text GR11 + GR9 require (copybook after REPLACING):
      *>   01 L1G2-A PIC X(3).
      *>   01 L1G2-B PIC 9(3)V9(3).
      *>   01 L1G2P-NAME PIC X(4) VALUE "WXYZ".
      *>   01 CNT-L1G2S PIC 9(2) VALUE 42.
      *> DERIVATION of every .out line:
      *>   A=[ABC] LEN=03  "ABCDEFG" moved to X(3) keeps the leftmost 3
      *>                   characters; FUNCTION LENGTH of X(3) is 3,
      *>                   moved to PIC 99 -> 03.
      *>   B=123456 LEN=06 123.456 moved to 9(3)V9(3) is stored as the
      *>                   six digits 123456 (implied point, no
      *>                   character for it); six character positions
      *>                   -> 06.
      *>   P=WXYZ          L1G2P-NAME exists only because LEADING
      *>                   ==PFX-== BY ==L1G2P-== joined L1G2P- to NAME
      *>                   with no space; its VALUE is WXYZ.
      *>   S=42            CNT-L1G2S exists only because TRAILING ==SFX==
      *>                   BY ==L1G2S== joined CNT- to L1G2S; VALUE 42.
      *> 2023 dir: nothing in GR11 varies by edition in the 2023 text,
      *>   so the golden sits at the default edition (the LEADING /
      *>   TRAILING legs are kept out of the 85 directory: their
      *>   introducing edition is not derivable from specs/).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G2M01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY gl2m2sp REPLACING ==L1G2N== BY ==3==
                              LEADING ==PFX-== BY ==L1G2P-==
                              TRAILING ==SFX== BY ==L1G2S==.
       01 W-LEN PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEFG" TO L1G2-A
           MOVE FUNCTION LENGTH(L1G2-A) TO W-LEN
           DISPLAY "A=[" L1G2-A "] LEN=" W-LEN
           MOVE 123.456 TO L1G2-B
           MOVE FUNCTION LENGTH(L1G2-B) TO W-LEN
           DISPLAY "B=" L1G2-B " LEN=" W-LEN
           DISPLAY "P=" L1G2P-NAME
           DISPLAY "S=" CNT-L1G2S
           GOBACK.
END PROGRAM L1G2M01.
*>--- test
*> id: pb1355-library-not-available
*> rules: [GR-7.2.3.4-2, DOC-A.1-40]
*> portable: unverified
*>---
*> ISO §2023:7.2.3.4 GR2 "Library-name-1 names a resource that shall be
*> available to the compiler and shall provide access to the library
*> text" (cite.py --check: OK §2023:7.2.3.4 GR2). No library PB1355NOLIB is
*> available, so the COPY is CBL3620 (kb/Work PB1355) - the text is
*> NOT taken from the default library instead (DOC-A.1-40: no fallback).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1355NL.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY PB1355NONE OF PB1355NOLIB.
01 W PIC X(2) VALUE "OK".
PROCEDURE DIVISION.
    DISPLAY W
    STOP RUN.
*>--- test
*> id: copy_nested_five_levels
*> rules: [GR-7.2.3.4-7]
*> accept: [2023]
*> files: [r34lvl2.cpy, r34lvl3.cpy, r34lvl4.cpy, r34lvl5.cpy]
*> portable: unverified
*>---
      *> kb/Work R34's legal half - 7.2.3.4 GR12: without REPLACING, library text may contain COPY
      *> statements and "the implementation shall support nesting of at least 5 levels, including
      *> the first COPY statement in the sequence". This chain is exactly five: this COPY ->
      *> r34lvl2 -> r34lvl3 -> r34lvl4 -> r34lvl5 (the declaring copybook). The ILLEGAL half -
      *> the same nesting UNDER a REPLACING phrase (GR10) - draws COBOL1640 and is pinned by
      *> CopyReplacingNestedCopyTests, unit-side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R34NEST5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY r34lvl2.
       PROCEDURE DIVISION.
           DISPLAY L5-VAR.
           GOBACK.
END PROGRAM R34NEST5.
