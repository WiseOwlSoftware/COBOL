*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: cobol_words_equate
*> rules: [GR-7.3.10.4-2]
*> accept: [2023]
*> portable: unverified
*>---
       >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWEQ.
       PROCEDURE DIVISION.
       MAIN.
           SHOW "EQUATE WORKS".
           GOBACK.
END PROGRAM CWEQ.
*>--- test
*> id: pb4573-cobol-words-synonym-of-display-is-no-operand-word
*> rules: [GR-7.3.10.4-2]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR2 (kb/Work PB4573): "When the EQUATE option is specified, the COBOL word that is the
*> content of literal-2 shall be treated as a synonym for the COBOL word that is the content of literal-1, and may
*> be used in any syntax requiring the use of the reserved word, context-sensitive word, or intrinsic function name
*> that is the content of literal-1."
*>   cite.py: OK  §2023:7.3.10.4 GR2  (General rules)
*> 8.3.2.1 rule 1: "Reserved words shall not be used as user-defined words or system-names." SHOW, a synonym for the
*> reserved word DISPLAY, is DISPLAY in this compilation group, so MOVE "A" TO SHOW names no data item and the program
*> is refused (COBOL0901). The refusal named the original, "'DISPLAY' is a reserved word", which the source never wrote;
*> it now names SHOW and the word it stands for, as the report of a synonym the lexer has no token for always did.
       >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4573SW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X.
       PROCEDURE DIVISION.
           MOVE "A" TO SHOW
           STOP RUN.
*>--- test
*> id: pb4572_cobol_words_synonym_of_comma_is_the_decimal_point_word
*> rules: [GR-7.3.10.4-2, GR-12.3.7.4-14]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR2 (kb/Work PB4572): "When the EQUATE option is specified, the COBOL word that is the
*> content of literal-2 shall be treated as a synonym for the COBOL word that is the content of literal-1, and may
*> be used in any syntax requiring the use of the reserved word, context-sensitive word, or intrinsic function name
*> that is the content of literal-1."
*>   cite.py: OK  §2023:7.3.10.4 GR2  (General rules)
*> 12.3.7.2 general format: [ DECIMAL-POINT IS COMMA ]  (cite.py: OK  §2023:12.3.7.2 (General format)). The clause requires
*> the reserved word COMMA (8.9), so CMA, its synonym, is the word the clause requires.
*> 12.3.7.4 GR14: "If the DECIMAL-POINT IS COMMA clause is specified, the functionality of the characters used to
*> represent the decimal separator and the grouping separator are exchanged."
*>   cite.py: OK  §2023:12.3.7.4 GR14  (General rules)
*> COMMA is a reserved word the lexer has no token for, so the directive reaches a synonym of it only by name. The
*> binder decided the clause by comparing the written word with COMMA, so CMA was refused (COBOL0894) and the program
*> that follows never compiled.
*> Why each leg can fail: DP is PIC 9,99 = one integer digit, the decimal point, two fractional digits; the literal
*> 1,5 is one and a half (GR14: the comma is the decimal separator). The item holds 1.50 and DISPLAY prints it in its
*> edited form, 1,50. If the clause were not in effect the literal 1,5 and the picture 9,99 would be refused.
*> EXPECTED OUTPUT: 1,50
       >>COBOL-WORDS EQUATE "COMMA" WITH "CMA"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4572DP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS CMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP PIC 9,99 VALUE 1,5.
       PROCEDURE DIVISION.
           DISPLAY DP
           GOBACK.
END PROGRAM PB4572DP.
*>--- test
*> id: pb1372_cobol_words_lexer_keywords
*> rules: [GR-7.3.10.4-2, GR-7.3.10.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1372 - ISO 1989:2023 7.3.10.4 GR2 and GR3: a synonym of PIC and a synonym of FUNCTION
      *> work wherever the keyword is required, and an UNDEFINEd PICTURE is a data-name.
       >>COBOL-WORDS EQUATE "PIC" WITH "PX"
       >>COBOL-WORDS EQUATE "FUNCTION" WITH "FN"
       >>COBOL-WORDS UNDEFINE "PICTURE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1372A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PX 9(3) VALUE 7.
       01 PICTURE PIC X(3) VALUE "PPP".
       01 Y PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X.
           DISPLAY PICTURE.
           DISPLAY FN UPPER-CASE(Y).
           GOBACK.
END PROGRAM PB1372A.
*>--- test
*> id: pb1372_cobol_words_substitute_keyword_omitted
*> rules: [GR-7.3.10.4-2, GR-7.3.10.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1372 - ISO 1989:2023 7.3.10.4 GR4 with 8.4.3.2.3 SR2: a SUBSTITUTE literal-5 for an intrinsic function whose name
      *> is a reserved word names that function in the REPOSITORY paragraph and, with FUNCTION omitted, in a reference.
       >>COBOL-WORDS SUBSTITUTE "SUM" BY "TOTAL"
       >>COBOL-WORDS SUBSTITUTE "LENGTH" BY "LEN"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1372C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TOTAL INTRINSIC
           FUNCTION LEN INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 99 VALUE 0.
       01 N PIC 99 VALUE 0.
       01 W PIC X(7) VALUE "abcdefg".
       PROCEDURE DIVISION.
       MAIN.
           MOVE TOTAL(1 2 3) TO T.
           DISPLAY T.
           MOVE LEN(W) TO N.
           DISPLAY N.
           GOBACK.
END PROGRAM PB1372C.
*>--- test
*> id: pb4572_cobol_words_synonym_of_symbol_is_the_currency_picture_word
*> rules: [GR-7.3.10.4-2, SR-12.3.7.3-23]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR2 (kb/Work PB4572): "When the EQUATE option is specified, the COBOL word that is the
*> content of literal-2 shall be treated as a synonym for the COBOL word that is the content of literal-1, and may
*> be used in any syntax requiring the use of the reserved word, context-sensitive word, or intrinsic function name
*> that is the content of literal-1."
*>   cite.py: OK  §2023:7.3.10.4 GR2  (General rules)
*> 12.3.7.2 general format: [ CURRENCY SIGN IS literal-7 [ WITH PICTURE SYMBOL literal-8 ] ] ...
*>   cite.py: OK  §2023:12.3.7.2 (General format)  (the SIGN IS literal-7 line)
*> 12.3.7.3 SR23: "If the PICTURE SYMBOL phrase is specified, literal-7 is the currency string and literal-8 is the
*> associated currency symbol."
*> SYMBOL is a context-sensitive word (8.10, CURRENCY clause) the lexer has no token for, and the word after PICTURE
*> reaches the binder as a picture-string token whose text the binder compared with SYMBOL. SYM, its synonym, is the
*> word the clause requires (GR2); the clause was refused with COBOL0892 ("expected WITH PICTURE SYMBOL, found PICTURE SYM").
*> Why each leg can fail: with the clause bound, U is the currency symbol of the string "USD" (SR23), so PIC U9.99
*> is a fixed insertion of the currency string before the digits (13.18.40.5 r5) and 5.25 edits to USD5.25 (the same
*> derivation as pb60_currency_sign_set's FU). If the clause were refused, U would be no picture symbol.
*> EXPECTED OUTPUT: FU=[USD5.25]
       >>COBOL-WORDS EQUATE "SYMBOL" WITH "SYM"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4572SY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYM "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FU PIC U9.99.
       PROCEDURE DIVISION.
           MOVE 5.25 TO FU
           DISPLAY "FU=[" FU "]"
           GOBACK.
END PROGRAM PB4572SY.
*>--- test
*> id: pb4239-cobol-words-synonym-of-extension-word-is-reserved
*> rules: [GR-7.3.10.4-2, SR-7.3.10.3-4]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.4 GR2 (cite.py --check 7.3.10.4 "shall be treated as a synonym for" -> OK 2)): JS is a synonym
*> for JSON, a reserved word of this implementation (4.2.10 3); 8.3.2.1 1)), so JS is reserved as JSON is and cannot be a
*> data-name. The directive itself is legal (JSON is a reserved word, SR3; JS is no reserved word, SR4); the refusal is at
*> the use, and its sentence names the reservation and the synonym as written (kb/Work PB4239, PB4573).
       >>COBOL-WORDS EQUATE "JSON" WITH "JS"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 JS PIC X VALUE "C".
       PROCEDURE DIVISION.
           DISPLAY JS.
           STOP RUN.
*>--- test
*> id: pb4488-cobol-words-synonym-of-copy-is-no-user-word
*> rules: [GR-7.3.10.4-2, SR-8.3.2.1-1]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR2 (kb/Work PB4488): "When the EQUATE
*> option is specified, the COBOL word that is the content of
*> literal-2 shall be treated as a synonym for the COBOL word that is
*> the content of literal-1".
*>   cite.py: OK  §2023:7.3.10.4 GR2  (General rules)
*> COPY is a reserved word (8.9), so CPY is a synonym for a reserved
*> word, and "Reserved words shall not be used as user-defined words
*> or system-names."
*>   cite.py: OK  §2023:8.3.2.1 SR1  (General)
*> The lexer has no token for COPY (the preprocessor reads it), so CPY
*> stayed a plain word and 01 CPY compiled.
       >>COBOL-WORDS EQUATE "COPY" WITH "CPY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4488D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CPY PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY CPY.
           STOP RUN.
*>--- test
*> id: pb4572_cobol_words_synonym_of_exception_object_is_the_register
*> rules: [GR-7.3.10.4-2, SR-8.4.3.6.3-2, GR-8.4.3.6.4-1]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR2 (kb/Work PB4572): "When the EQUATE option is specified, the COBOL word that is the
*> content of literal-2 shall be treated as a synonym for the COBOL word that is the content of literal-1, and may
*> be used in any syntax requiring the use of the reserved word, context-sensitive word, or intrinsic function name
*> that is the content of literal-1."
*>   cite.py: OK  §2023:7.3.10.4 GR2  (General rules)
*> 8.4.3.6.3 SR2: "EXCEPTION-OBJECT is implicitly described as class object and category object reference, as an
*> external data item, and as a universal object reference."
*>   cite.py: OK  §2023:8.4.3.6.3 SR2  (Syntax rules)
*> 8.4.3.6.4 GR1: "EXCEPTION-OBJECT references the current exception object. If an exception object is not
*> associated with the current exception, EXCEPTION-OBJECT is set to null."
*>   cite.py: OK  §2023:8.4.3.6.4 GR1  (General rules)
*> EXCEPTION-OBJECT is a reserved word the lexer has no token for (the grammar reads it as an ordinary word), so the
*> directive reaches a synonym of it only by name. The compiler asked the written spelling and read EXO as an
*> undefined name (COBOL1639) AND as a reserved word used as a user-defined word (COBOL0901), though GR2 makes EXO the
*> register itself.
*> Why each leg can fail: no exception condition has occurred, so no exception object is associated with the current
*> exception and the register is null (GR1) - through the synonym and through the word itself, which stays usable
*> (EQUATE adds a synonym, it removes nothing). EXO = NULL and EXO = EXCEPTION-OBJECT (one instance per run unit,
*> 8.4.3.6.4 GR2: the same object reference) are both true. A compiler that read EXO as a user-defined word refuses
*> the program; one that read it as an undeclared name would too.
*> EXPECTED OUTPUT: EXO NULL / EO NULL / SAME
       >>COBOL-WORDS EQUATE "EXCEPTION-OBJECT" WITH "EXO"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4572EO.
       PROCEDURE DIVISION.
           IF EXO = NULL
              DISPLAY "EXO NULL"
           END-IF
           IF EXCEPTION-OBJECT = NULL
              DISPLAY "EO NULL"
           END-IF
           IF EXO = EXCEPTION-OBJECT
              DISPLAY "SAME"
           END-IF
           GOBACK.
END PROGRAM PB4572EO.
*>--- test
*> id: pb1372-cobol-words-undefined-picture-syntax-withdrawn
*> rules: [GR-7.3.10.4-3]
*> portable: unverified
*>---
*> ISO 7.3.10.4 GR3 (kb/Work PB1372): when the UNDEFINE option is specified, "any syntax requiring the use of the
*> COBOL word that is the content of literal-3 shall not be available for use in this compilation group". PICTURE is
*> withdrawn here, so it is a user-defined word and `PICTURE X(3)` is no PICTURE clause: the lexer must not open
*> its picture-string mode on the word, and the entry is a syntax error.
       >>COBOL-WORDS UNDEFINE "PICTURE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1372N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PICTURE X(3).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb4309-cobol-words-undefine-intrinsic-name
*> rules: [GR-7.3.10.4-3]
*> portable: unverified
*>---
*> ISO 7.3.10.4 GR3 (kb/Work PB4309): when UNDEFINE is specified, "any syntax requiring the use of the COBOL word that is
*> the content of literal-3 shall not be available for use in this compilation group". LENGTH is an intrinsic function
*> name (15.50), so FUNCTION LENGTH is refused here - and the refusal names the UNDEFINE that withdrew the word (COBOL5776),
*> never the sentence a misspelling draws ("not an intrinsic function of ISO/IEC 1989"), which is false of LENGTH.
       >>COBOL-WORDS UNDEFINE "LENGTH"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4309UND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION LENGTH(S).
           STOP RUN.
*>--- test
*> id: pb4572-cobol-words-undefined-comma-is-no-decimal-point-word
*> rules: [GR-7.3.10.4-3, GR-12.3.7.4-14]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR3 (kb/Work PB4572): "When the UNDEFINE option is specified, the COBOL word that is the
*> content of literal-3 shall no longer be reserved or restricted in any way, and may be used as a user-defined
*> intrinsic name, data-name or any other user-defined word."
*>   cite.py: OK  §2023:7.3.10.4 GR3  (General rules)
*> COMMA, undefined, is a user-defined word in this compilation group and the syntax that requires the reserved word
*> COMMA is not available there: DECIMAL-POINT IS COMMA is refused (COBOL0894) and the comma is no decimal separator.
*> Before the fix the binder's spelling test of COMMA took the withdrawn word for the clause's word and accepted it.
       >>COBOL-WORDS UNDEFINE "COMMA"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4572NC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP PIC 9V99 VALUE 1.5.
       PROCEDURE DIVISION.
           DISPLAY DP
           STOP RUN.
