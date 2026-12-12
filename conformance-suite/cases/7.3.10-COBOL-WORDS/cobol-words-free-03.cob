*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: cobol-words-reserve-rejects
*> rules: [GR-7.3.10.4-5]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR5 - a >>COBOL-WORDS RESERVE'd word shall not be used as a
*> user-defined word: FOO is reserved for this group, so 01 FOO is rejected (COBOL0901).
       >>COBOL-WORDS RESERVE "FOO"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWRSV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FOO PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY FOO.
           STOP RUN.
*>--- test
*> id: pb4312-reserved-fresh-word-named-as-written
*> rules: [GR-7.3.10.4-5, SR-7.3.10.3-4]
*> portable: unverified
*>---
*> kb/Work PB4312. ISO 7.3.10.4 GR5: "When the RESERVE option is used, then the content of literal-6 shall not be
*> used as a user-defined word within this compilation group." literal-6 is written "café" and the data-name CAFÉ:
*> ISO 8.1.3.2 4) ("Extended letters in user-defined words are subject to the following rules") folds the two to one
*> word, so 01 CAFÉ is refused (COBOL0901). The refusal names the word the source writes, 'CAFÉ' (its basic letters
*> upper-cased), never the fold's spelling 'CAFé'. It fails if the message prints a spelling the user did not write.
>>COBOL-WORDS RESERVE "café"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4312R.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CAFÉ PIC X.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
*>--- test
*> id: pb4488-cobol-words-copy-phrase-word-respelled
*> rules: [GR-7.3.10.4-6]
*> files: [PB4488CB.cpy]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR6 (kb/Work PB4488): "6) A COBOL-WORDS
*> directive does not affect any Compiler directing statements or
*> Compiler directives." The compiler directing statements are the
*> COPY statement and the REPLACE statement (7.2.2.2), found and
*> applied in Steps 1 to 3 of 7.2.1, before the actions of the
*> directive in Step 4.
*>   cite.py: OK  §2023:7.3.10.4 GR6  (General rules)
*>   cite.py: OK  §2023:7.2.2.2   (Compiler directing statements)
*> EQUATE "REPLACING" WITH "RPLG" changes nothing the COPY statement
*> reads: the COPY statement (Step 1) is read before the directive
*> acts (Step 4), so RPLG is no REPLACING phrase of it, and the
*> statement is refused for a word its general format (7.2.3.2) does
*> not allow there.
       >>COBOL-WORDS EQUATE "REPLACING" WITH "RPLG"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4488G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB4488CB RPLG ==X== BY ==DISPLAY==.
           STOP RUN.
*>--- test
*> id: pb4488-cobol-words-copy-synonym-begins-no-statement
*> rules: [GR-7.3.10.4-6]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR6 (kb/Work PB4488): "6) A COBOL-WORDS
*> directive does not affect any Compiler directing statements or
*> Compiler directives." The compiler directing statements are the
*> COPY statement and the REPLACE statement (7.2.2.2), found in
*> Step 1 of 7.2.1, before the actions of the directive in Step 4.
*>   cite.py: OK  §2023:7.3.10.4 GR6  (General rules)
*>   cite.py: OK  §2023:7.2.2.2   (Compiler directing statements)
*> EQUATE "COPY" WITH "CPY" is a legal directive (7.3.10.3 SR3 admits
*> any reserved word as literal-1), and it changes nothing the COPY
*> statement reads. So CPY BOOK. begins no COPY statement, and after
*> Step 4 CPY is a synonym for COPY, a word that no statement of the
*> compilation stage begins with: the program is refused. The report
*> says so beside the syntax error (COBOL6085, a warning) instead of
*> guessing that a period is missing from the sentence before.
       >>COBOL-WORDS EQUATE "COPY" WITH "CPY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4488B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
           CPY BOOK.
           STOP RUN.
*>--- test
*> id: pb4488-cobol-words-replace-phrase-word-respelled
*> rules: [GR-7.3.10.4-6]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR6 (kb/Work PB4488): "6) A COBOL-WORDS
*> directive does not affect any Compiler directing statements or
*> Compiler directives." The compiler directing statements are the
*> COPY statement and the REPLACE statement (7.2.2.2), found and
*> applied in Steps 1 to 3 of 7.2.1, before the actions of the
*> directive in Step 4.
*>   cite.py: OK  §2023:7.3.10.4 GR6  (General rules)
*>   cite.py: OK  §2023:7.2.2.2   (Compiler directing statements)
*> EQUATE "BY" WITH "BYX" changes nothing the REPLACE statement
*> reads either: BY is a word of the statement's own general format
*> (7.2.4.2), so BYX is no BY there, and the REPLACE statement lacks
*> the BY its format requires.
       >>COBOL-WORDS EQUATE "BY" WITH "BYX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4488F.
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==QQ== BYX =="Z"==.
           DISPLAY QQ.
           STOP RUN.
*>--- test
*> id: pb4488-cobol-words-replace-synonym-begins-no-statement
*> rules: [GR-7.3.10.4-6]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR6 (kb/Work PB4488): "6) A COBOL-WORDS
*> directive does not affect any Compiler directing statements or
*> Compiler directives." The compiler directing statements are the
*> COPY statement and the REPLACE statement (7.2.2.2), found and
*> applied in Steps 1 to 3 of 7.2.1, before the actions of the
*> directive in Step 4.
*>   cite.py: OK  §2023:7.3.10.4 GR6  (General rules)
*>   cite.py: OK  §2023:7.2.2.2   (Compiler directing statements)
*> EQUATE "REPLACE" WITH "RPL" changes nothing the REPLACE statement
*> reads: RPL OFF. is no REPLACE statement, and after Step 4 RPL is a
*> synonym for a word that begins no statement of the compilation
*> stage, so the program is refused (and COBOL6085 names the
*> directive and the rule beside the syntax error).
       >>COBOL-WORDS EQUATE "REPLACE" WITH "RPL"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4488C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==QQ== BY =="Z"==.
           DISPLAY QQ.
           RPL OFF.
           STOP RUN.
*>--- test
*> id: pb1373-cobol-words-sr1-equated-header
*> rules: [SR-7.3.10.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR1 (cite.py --check 7.3.10.3 "The COBOL-WORDS directive may be specified only before the
*> first IDENTIFICATION DIVISION" -> OK 1)) with 7.3.10.4 GR2: after EQUATE "IDENTIFICATION" WITH "IDENT", IDENT DIVISION. is the
*> first identification division header, so the COBOL-WORDS directive below it is written after the region closed.
*> It was accepted: the boundary was read on the raw text. kb/Work PB1373.
       >>COBOL-WORDS EQUATE "IDENTIFICATION" WITH "IDENT"
       IDENT DIVISION.
       >>COBOL-WORDS RESERVE "ZQX"
       PROGRAM-ID. PB1373N02.
       PROCEDURE DIVISION.
           DISPLAY "SR1-MISSED".
           STOP RUN.
*>--- test
*> id: pb6439-cobol-words-after-spaced-header
*> rules: [SR-7.3.10.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.3 SR1 - a >>COBOL-WORDS directive may be specified only before the first
*> IDENTIFICATION DIVISION. The header words are separated by a RUN of separator spaces (two here),
*> so the header is the unit start and the directive below it is out of place (COBOL2652, kb/Work PB6439).
       IDENTIFICATION  DIVISION.
       >>COBOL-WORDS UNDEFINE "ZQX"
       PROGRAM-ID. PB6439A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB6439A".
           STOP RUN.
*>--- test
*> id: pb6439-cobol-words-before-spaced-header
*> rules: [SR-7.3.10.3-1]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.3 SR1 - a >>COBOL-WORDS directive before the first IDENTIFICATION DIVISION is
*> legal, the header words being separated by a run of spaces (kb/Work PB6439).
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION  DIVISION.
       PROGRAM-ID. PB6439B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB6439B".
           GOBACK.
END PROGRAM PB6439B.
*>--- test
*> id: pb1373_cobol_words_separators_header_populations
*> rules: [SR-7.3.10.3-1, SR-7.3.10.3-4, FMT-7.3.10.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1373 (and PB2003) - ISO/IEC 1989:2023 7.3.10 COBOL-WORDS, read as the standard writes it.
      *> (1) 8.3.5 2): "The COBOL characters comma and semicolon, immediately followed by a space, are separators that
      *>     may be used anywhere the separator space is used."  EQUATE "DISPLAY", WITH "SHOW" and EQUATE
      *>     "IDENTIFICATION"; WITH "IDENT" are the entries a space writes; SHOW is DISPLAY (7.3.10.4 GR2).
      *> (2) 7.3.10.3 SR1: "The COBOL-WORDS directive may be specified only before the first IDENTIFICATION DIVISION" -
      *>     and by 7.3.10.4 GR2 IDENT DIVISION. IS that division's header, so the entries above it are legal and the
      *>     program is read with the group's synonyms.
      *> (3) 7.3.10.3 SR4: the fresh word is "a COBOL word that meets the requirements for a user-defined data-name" and is
      *>     none of the 2023 reserved, context-sensitive or intrinsic-function words: AUTHOR (a 1985 reserved word that
      *>     8.9 no longer lists) and MY_WORD (8.3.2.1: the underscore is a word character) are both fresh words.
      *> (4) 7.2.1: directives are "syntactically correct in the initial source text and library text" - the omitted
      *>     branch below holds a TURN and a COBOL-WORDS directive that are, separators and all, so nothing is reported.
      *> Each leg can fail: a space-only tokenizer reads the commas into the words (1623); the unit boundary read on the
      *> raw text misses IDENT and judges nothing (the negative half is negative/pb1373-cobol-words-sr1-equated-header);
      *> a lexer-keyword population refuses RESERVE "AUTHOR"; a word-shape check without the underscore refuses MY_WORD.
       >>COBOL-WORDS EQUATE "DISPLAY", WITH "SHOW"
       >>COBOL-WORDS EQUATE "IDENTIFICATION"; WITH "IDENT"
       >>COBOL-WORDS RESERVE "AUTHOR"
       >>COBOL-WORDS RESERVE "MY_WORD"
       >>IF 1 = 2
       >>TURN EC-SIZE, EC-BOUND CHECKING ON
       >>COBOL-WORDS EQUATE "MOVE"; WITH "PUT"
       >>END-IF
       IDENT DIVISION.
       PROGRAM-ID. PB1373SEPARATORS.
       PROCEDURE DIVISION.
           SHOW "PB1373 OK"
           GOBACK.
END PROGRAM PB1373SEPARATORS.
*>--- test
*> id: pb1373-cobol-words-unterminated-literal
*> rules: [SR-7.3.10.3-2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR2 (cite.py --check 7.3.10.3 "Each literal shall be an alphanumeric literal" -> OK 2)):
*> an operand with no closing quotation symbol is no alphanumeric literal. It used to be read as one, to the end of the line,
*> and the word FOO was reserved. kb/Work PB1373.
       >>COBOL-WORDS RESERVE "FOO
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1373N01.
       PROCEDURE DIVISION.
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1373-cobol-words-sr3-word-in-no-2023-list
*> rules: [SR-7.3.10.3-3]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR3 (cite.py --check 7.3.10.3 "The content of literal-1, literal-3, and literal-4 shall be a
*> reserved word, a context-sensitive word, or an intrinsic function name" -> OK 3)): AUTHOR is in none of 8.9, 8.10 and 8.11
*> (a 1985 reserved word the 2023 list no longer holds), so UNDEFINE "AUTHOR" names no word to undefine. It was accepted
*> because the lexer tokenizes AUTHOR. kb/Work PB1373.
       >>COBOL-WORDS UNDEFINE "AUTHOR"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1373N03.
       PROCEDURE DIVISION.
           DISPLAY "A".
           STOP RUN.
