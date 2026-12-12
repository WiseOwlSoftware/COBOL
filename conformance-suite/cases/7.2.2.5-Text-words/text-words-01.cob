      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1350_text_words_85
      *> rules: [GR-7.2.2.5-1, GR-7.2.2.5-2, GR-7.2.2.5-3, GR-7.2.3.4-6, GR-7.2.3.4-9, GR-7.2.4.4-2, GR-7.2.4.4-8, 1985-GR-III.2-L4.2, 1985-GR-XII.2.4-8, 1985-GR-XII.3.4-1, 1985-GR-XII.3.4-9]
      *> accept: [85]
      *> files: [pb1350cb.cpy]
      *>---
      *> kb/Work PB1350 / PB1351 / PB1354 - COPY REPLACING and REPLACE
      *> match over ISO 7.2.2.5 TEXT-WORDS, compared per 7.2.4.4 8) c)
      *> and 7.2.3.4 9) c); the COPY statement ends at its SEPARATOR
      *> period (7.2.3.4 GR6).
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   7.2.2.5 1) "the colon, the right parenthesis, and the left
      *>     parenthesis characters, in any context except within
      *>     alphanumeric or national literals, are treated as
      *>     separators"                                   -> OK 1)
      *>   7.2.2.5 2) "an alphanumeric, boolean, or national literal
      *>     including the opening and closing delimiters" -> OK 2)
      *>   8.3.5 2) "The COBOL characters comma and semicolon,
      *>     immediately followed by a space, are separators" -> OK 2)
      *>   8.3.5 3) "The COBOL character period, when followed by a
      *>     space, is a separator"                        -> OK 3)
      *>   7.2.4.4 8) c) 3. "Except when used in the non-hexadecimal
      *>     formats of alphanumeric and national literals ... each
      *>     lowercase letter is equivalent to its corresponding
      *>     uppercase letter"                             -> OK 8)
      *>   7.2.4.4 8) c) 4. b. "two contiguous occurrences
      *>     of the character used as the quotation symbol ... are
      *>     treated as a single occurrence"                -> OK 8)
      *>     (4. a., "The two representations of the quotation symbol
      *>     match", needs the apostrophe, a COBOL-2002 quotation
      *>     symbol: its leg is in 8.3.5-Separators/
      *>     pb5160_apostrophe_quotation_symbol, kb/Work PB5160.)
      *>   7.2.3.4 6) "... ending with the separator period,
      *>     inclusive"                                    -> OK 6)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [AB]     TBL(1:5): the colon separates, so 5 is a text-word
      *>            and ==5== BY ==2== makes TBL(1:2). A tokenizer
      *>            that keeps "1:5" whole prints [ABCDE].
      *>   [   12]  Z,ZZ9 is ONE text-word (its comma is not followed
      *>            by a space), so ==ZZ9== does not match inside it.
      *>            Splitting at the comma makes Z,999 -> [0,012].
      *>   [ 7.00]  ZZ.ZZ is ONE text-word; ==ZZ== BY ==99== inside it
      *>            would make 99.99 -> [07.00].
      *>   [P"Q]    "P""Q" is ONE literal text-word (content P"Q), so
      *>            =="Q"== cannot match its tail -> not [P"Z].
      *>   [xyz]    "abc" equals pseudo-text "abc" character for
      *>   [ABC]    character; "ABC" does NOT (case is significant in
      *>            literal content) -> a case-folding compare prints
      *>            [xyz] twice.
      *>   [ZZZ]    COPY ... REPLACING ==VALUE "AAA".== ...: the period
      *>            inside pseudo-text is an operand text-word, not the
      *>            statement's end; the library's VALUE "AAA". is
      *>            replaced. A scan to the first '.' fails to compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1350TW85.
       REPLACE ==5== BY ==2== ==ZZ9== BY ==999== ==ZZ== BY ==99==
               =="Q"== BY =="Z"== =="abc"== BY =="xyz"==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL   PIC X(6) VALUE "ABCDEF".
       01 N-ED  PIC Z,ZZ9.
       01 P-ED  PIC ZZ.ZZ.
       01 LIT1  PIC X(3) VALUE "P""Q".
       COPY pb1350cb REPLACING ==VALUE "AAA".== BY ==VALUE "ZZZ".==.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" TBL(1:5) "]"
           MOVE 12 TO N-ED
           DISPLAY "[" N-ED "]"
           MOVE 7 TO P-ED
           DISPLAY "[" P-ED "]"
           DISPLAY "[" LIT1 "]"
           DISPLAY "[" "abc" "]"
           DISPLAY "[" "ABC" "]"
           DISPLAY "[" CB-V "]"
           EXIT PROGRAM.
       END PROGRAM PB1350TW85.
      *>--- test
      *> id: pb1354_copy_header_2002
      *> rules: [GR-7.2.2.5-2, GR-7.2.3.4-8, GR-7.2.3.4-9, GR-7.2.4.4-8, FMT-7.2.3.2, SR-7.2.3.3-5]
      *> accept: [2002]
      *> files: [pb1354cb.cpy]
      *> portable: unverified
      *> constructs: [copy-literal-name-2002, copy-suppress-2002]
      *>---
      *> kb/Work PB1354 / PB1350 - the COPY statement is PARSED in its
      *> 7.2.3.2 general-format order over 7.2.2.5 text-words, and
      *> prefixed literals and concatenation operands are whole
      *> text-words under REPLACE.
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   7.2.3.4 8) "Each matched occurrence of pseudo-text-1 ... in
      *>     the library text is replaced by the corresponding
      *>     pseudo-text-2"                                -> OK 8)
      *>   7.2.3.3 5) "Literal-1 and literal-2 shall be alphanumeric
      *>     literals"                                     -> OK SR5
      *>   7.2.2.5 2) "an alphanumeric, boolean, or national literal
      *>     including the opening and closing delimiters" -> OK 2)
      *>   8.3.5 5) opening delimiters "the two contiguous characters
      *>     B", B', N", N', X", and X'"                   -> OK 5)
      *>   7.2.4.4 8) c) 2. "Each operand and operator of a
      *>     concatenation expression is a separate text-word" -> OK 8)
      *> The general format prints [ SUPPRESS PRINTING ] BEFORE the
      *> optional REPLACING phrase (PRINTING is not underlined).
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [HELLO]  COPY "pb1354cb" SUPPRESS PRINTING REPLACING ...:
      *>            literal-1 names the library text by its value, and
      *>            the REPLACING phrase after SUPPRESS is applied, so
      *>            BB-Y is declared. A positional header scan drops
      *>            the phrase and BB-Y is undefined.
      *>   [HELLO]  the same with bare SUPPRESS (CC-Z).
      *>   [A]      X"41" is ONE text-word; =="41"== cannot match its
      *>            tail (a split prefix prints [B]).
      *>   [ABZZ]   "AB" & "CD": the operand "CD" is a text-word of its
      *>            own and =="CD"== replaces it.
      *>   [AC]     "A" & X"42": the prefixed operand X"42" is ONE
      *>            text-word, matched whole by ==X"42"==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1354HDR02.
       REPLACE =="41"== BY =="42"== =="CD"== BY =="ZZ"==
               ==X"42"== BY ==X"43"==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "pb1354cb" SUPPRESS PRINTING
            REPLACING ==AA-X== BY ==BB-Y==.
       COPY pb1354cb SUPPRESS REPLACING ==AA-X== BY ==CC-Z==.
       01 H1 PIC X VALUE X"41".
       01 C1 PIC X(4) VALUE "AB" & "CD".
       01 C2 PIC X(2) VALUE "A" & X"42".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" BB-Y "]"
           DISPLAY "[" CC-Z "]"
           DISPLAY "[" H1 "]"
           DISPLAY "[" C1 "]"
           DISPLAY "[" C2 "]"
           GOBACK.
       END PROGRAM PB1354HDR02.
      *>--- test
      *> id: pb5608-copy-pseudo-text-coded-set-character-accepted
      *> rules: [GR-7.2.2.5-3]
      *> accept: [2014, 2023]
      *> files: [PB5608U.cpy]
      *> portable: unverified
      *>---
      *> §2023:7.2.2.5 GR3 (cite.py --check: OK; §2014:7.2.1.4 3) alike):
      *> a text-word is "any other character or sequence of contiguous
      *> characters from the compile-time coded character set, bounded
      *> by separators". Pseudo-text-1 below is X, U+20AC EURO SIGN:
      *> one text-word from 2014, matching the library text's X<U+20AC>,
      *> which is replaced by "Z" before any word rule could see it.
      *> EDITIONS. Before 2014 a text-word is COBOL characters
      *> (§1985:III.2, §2002:7.1.1.4 GR3), so 85 and 2002 refuse the
      *> operand (COBOL2572, kb/Work PB5608). Written as word-1 the same
      *> characters are refused at every edition, 2014 included: word-1
      *> is a COBOL word (pb5608-copy-replacing-word-non-cobol-character-
      *> refused, pb5608-copy-replacing-word-non-cobol-character-
      *> refused-85).
      *> EXPECTED OUTPUT, DERIVED: Z (the library's DISPLAY X<U+20AC>
      *> with the word replaced); a refusal, or no output, fails.
      *> CAN FAIL: if the operand screen refused the 2014 text-word, or
      *> if ==X<U+20AC>== failed to match, the library word X<U+20AC>
      *> would reach the lexer, which refuses it as no COBOL word
      *> (COBOL2773) at 2014 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608U.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5608U REPLACING ==X€== BY =="Z"==.
           GOBACK.
       END PROGRAM PB5608U.
