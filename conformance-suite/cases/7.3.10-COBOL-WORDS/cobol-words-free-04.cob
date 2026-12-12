*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4586-cobol-words-sr3-verdict-beside-a-parse-error
*> rules: [SR-7.3.10.3-3]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR3 (cite.py --check 7.3.10.3 "The content of literal-1, literal-3, and literal-4 shall be a
*> reserved word, a context-sensitive word, or an intrinsic function name" -> OK 3)): AUTHOR is in none of 8.9, 8.10 and
*> 8.11, so the directive violates SR3 whether or not the program it heads parses. The statement MOVE TO. is a syntax
*> error; the COBOL1623 verdict on the directive is reported beside it. Before kb/Work PB4586 only the parse error was.
       >>COBOL-WORDS UNDEFINE "AUTHOR"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4586N1.
       PROCEDURE DIVISION.
           MOVE TO.
           STOP RUN.
*>--- test
*> id: pb4239_cobol_words_undefine_comp_3_keeps_computational_3
*> rules: [SR-7.3.10.3-3, GR-7.3.10.4-3]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR3 (cite.py --check 7.3.10.3 "The content of literal-1, literal-3, and literal-4 shall be a
*> reserved word, a context-sensitive word, or an intrinsic function name" -> OK 3)) with 4.2.10 3) and 8.3.2.1 1): COMP-3 is a
*> reserved word this implementation adds (docs/CONFORMANCE.md D-RW1), so UNDEFINE "COMP-3" is legal and, by 7.3.10.4 GR3,
*> frees only that word: COMP-3 is a data-name here, and COMPUTATIONAL-3, a different word, still names the packed usage.
*> S9(5) packed takes ceil((5+1)/2) = 3 bytes, and DISPLAY of a numeric item shows its decimal point and sign: +00012.
*> Leg that can fail: the directive refused (COBOL1623), or the freed word taking COMPUTATIONAL-3 with it.
       >>COBOL-WORDS UNDEFINE "COMP-3"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COMP-3 PIC X VALUE "C".
       01 A PIC S9(5) USAGE COMPUTATIONAL-3 VALUE 12.
       PROCEDURE DIVISION.
           DISPLAY COMP-3 " " A " " FUNCTION BYTE-LENGTH(A).
           GOBACK.
END PROGRAM PB4239E2.
*>--- test
*> id: pb4239_cobol_words_undefine_json_is_a_data_name
*> rules: [SR-7.3.10.3-3, GR-7.3.10.4-3]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR3 (cite.py --check 7.3.10.3 "The content of literal-1, literal-3, and literal-4 shall be a
*> reserved word, a context-sensitive word, or an intrinsic function name" -> OK 3)): JSON is a reserved word of this
*> implementation (4.2.10 3: "additional reserved words" as nonstandard extensions; 8.3.2.1 1) "Reserved words shall not be
*> used as user-defined words"), so UNDEFINE "JSON" names a reserved word and is legal. 7.3.10.4 GR3 (OK 3)): the word "shall
*> no longer be reserved or restricted in any way, and may be used as a user-defined intrinsic name, data-name or any other
*> user-defined word", so JSON is the data-name below. D.12.3: UNDEFINE "can be useful when a change of compiler that includes
*> new reserved words that conflict with existing code" (owner decision 2026-10-31, kb/Work PB4239).
*> Leg that can fail: the directive refused with COBOL1623 "is not a reserved word" for a word the compiler reserves.
       >>COBOL-WORDS UNDEFINE "JSON"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 JSON PIC X VALUE "J".
       PROCEDURE DIVISION.
           DISPLAY JSON.
           GOBACK.
END PROGRAM PB4239E1.
*>--- test
*> id: pb4239_cobol_words_substitute_comp_3
*> rules: [SR-7.3.10.3-3, GR-7.3.10.4-4]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR3 (cite.py --check 7.3.10.3 "The content of literal-1, literal-3, and literal-4 shall be a
*> reserved word, a context-sensitive word, or an intrinsic function name" -> OK 3)) with 4.2.10 3) and 8.3.2.1 1): COMP-3 is a
*> reserved word this implementation adds (docs/CONFORMANCE.md D-RW1), so SUBSTITUTE "COMP-3" BY "PACK3" names a reserved
*> word and is legal. 7.3.10.4 GR4 (cite.py --check 7.3.10.4 "the content of literal-4 shall no longer be a reserved word,
*> a context-sensitive word, nor an intrinsic function name within this compilation group" -> OK 4)): COMP-3 is a data-name
*> below, and PACK3 now stands for the packed-decimal usage it was. S9(5) packed takes 3 bytes.
*> Leg that can fail: the directive refused (COBOL1623), or PACK3 not taking the usage.
       >>COBOL-WORDS SUBSTITUTE "COMP-3" BY "PACK3"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COMP-3 PIC X VALUE "C".
       01 A PIC S9(5) USAGE PACK3 VALUE 12.
       PROCEDURE DIVISION.
           DISPLAY COMP-3 " " A " " FUNCTION BYTE-LENGTH(A).
           GOBACK.
END PROGRAM PB4239E3.
*>--- test
*> id: pb4239_cobol_words_substitute_json_is_a_data_name
*> rules: [SR-7.3.10.3-3, GR-7.3.10.4-4, SR-7.3.10.3-4]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.4 GR4 (cite.py --check 7.3.10.4 "the content of literal-4 shall no longer be a reserved word, a
*> context-sensitive word, nor an intrinsic function name within this compilation group" -> OK 4)): SUBSTITUTE "JSON" BY "JSN"
*> frees JSON, a reserved word of this implementation (4.2.10 3; SR3 allows it), so JSON is the data-name below, and JSN, which
*> replaces it, is not used as one. Review R1-1 of kb/Work PB4239: the refusal of JSN as a data-name names GR4, never GR2.
*> Leg that can fail: JSON still refused as a user-defined word after the SUBSTITUTE.
       >>COBOL-WORDS SUBSTITUTE "JSON" BY "JSN"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 JSON PIC X VALUE "D".
       PROCEDURE DIVISION.
           DISPLAY JSON.
           GOBACK.
END PROGRAM PB4239E8.
*>--- test
*> id: pb1373-cobol-words-fresh-word-too-long
*> rules: [SR-7.3.10.3-4]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR4 (cite.py --check 7.3.10.3 "shall be a COBOL word that meets the requirements for a user-defined
*> data-name" -> OK 4)) with 8.3.2.1 ("not more than 63 characters"): a 64-character fresh word is no user-defined word. A word
*> no statement uses never reaches the tree funnel that asks the 63-character ceiling of the rest, so this directive asks it.
*> Free form (the operand is wider than margin R). kb/Work PB1373.
>>SOURCE FORMAT FREE
>>COBOL-WORDS RESERVE "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKL"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1373N04.
PROCEDURE DIVISION.
    DISPLAY "A".
    STOP RUN.
*>--- test
*> id: pb4239-cobol-words-extension-word-is-no-fresh-word
*> rules: [SR-7.3.10.3-4]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR4 (cite.py --check 7.3.10.3 "The content of literal-2, literal-5, and literal-6 shall not be a
*> reserved word, a context-sensitive word, nor an intrinsic function-name" -> OK 4)): COMP-3 is a reserved word of this
*> implementation (4.2.10 3) additional reserved words; 8.3.2.1 1)), so it cannot be the new word of an EQUATE. The refusal
*> names the reservation (docs/CONFORMANCE.md D-RW1). Before kb/Work PB4239 this compiled clean.
       >>COBOL-WORDS EQUATE "MOVE" WITH "COMP-3"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E5.
       PROCEDURE DIVISION.
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb4312-fresh-word-diagnostic-spelled-as-written
*> rules: [SR-7.3.10.3-4]
*> portable: unverified
*>---
*> kb/Work PB4312. ISO 7.3.10.3 SR4: "The content of each of these literals shall be a COBOL word" (literal-6 among
*> them), and 8.3.2.1 puts no hyphen last: "CAFÉ-" is refused (COBOL1623). The refusal names the word as written,
*> 'CAFÉ-', never the Annex C fold's 'CAFé-'. It fails if the message prints a spelling the user did not write.
>>COBOL-WORDS RESERVE "CAFÉ-"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4312S.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
*>--- test
*> id: pb4239-cobol-words-reserve-extension-word
*> rules: [SR-7.3.10.3-4, GR-7.3.10.4-5]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.3 SR4 (cite.py --check 7.3.10.3 "The content of literal-2, literal-5, and literal-6 shall not be a
*> reserved word, a context-sensitive word, nor an intrinsic function-name" -> OK 4)): literal-6 of RESERVE shall not be a
*> reserved word, and JSON is one of this implementation (4.2.10 3); 8.3.2.1 1)). RESERVE "JSON" adds a word the compiler
*> already reserves; the standard refuses it, though GnuCOBOL accepts it. Before kb/Work PB4239 this compiled clean.
       >>COBOL-WORDS RESERVE "JSON"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E6.
       PROCEDURE DIVISION.
           DISPLAY "A".
           STOP RUN.
