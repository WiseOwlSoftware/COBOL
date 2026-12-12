*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4573-cobol-words-undefined-symbol-withdrawn-from-currency-picture
*> rules: [GR-7.3.10.4-3, SR-12.3.7.3-23]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR3 (kb/Work PB4573): "When the UNDEFINE option is specified, the COBOL word that is the
*> content of literal-3 shall no longer be reserved or restricted in any way, and may be used as a user-defined
*> intrinsic name, data-name or any other user-defined word, and any syntax requiring the use of the COBOL word that is
*> the content of literal-3 shall not be available for use in this compilation group."
*>   cite.py: OK  §2023:7.3.10.4 GR3  (General rules)
*> SYMBOL (a context-sensitive word, 8.10; 7.3.10.3 SR3 admits it as literal-3), undefined, is a user-defined word in
*> this compilation group, and the WITH PICTURE SYMBOL phrase of the CURRENCY SIGN clause (12.3.7.2) requires it, so the
*> phrase is not available and this program is refused. The refusal read "expected 'WITH PICTURE SYMBOL', found 'PICTURE
*> SYMBOL'", which asks for the word the program wrote; it now names the directive.
       >>COBOL-WORDS UNDEFINE "SYMBOL"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4573US.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FU PIC 9.99.
       PROCEDURE DIVISION.
           MOVE 5.25 TO FU
           DISPLAY FU
           STOP RUN.
*>--- test
*> id: cobol_words_substitute
*> rules: [GR-7.3.10.4-4]
*> accept: [2023]
*> portable: unverified
*>---
       >>COBOL-WORDS SUBSTITUTE "DISPLAY" BY "SHOW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DISPLAY PIC X(9) VALUE "AS-A-NAME".
       PROCEDURE DIVISION.
       MAIN.
           SHOW DISPLAY.
           GOBACK.
END PROGRAM CWSU.
*>--- test
*> id: pb1372_cobol_words_substitute_keyword_functions
*> rules: [GR-7.3.10.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1372 - ISO 1989:2023 7.3.10.4 GR4: SUBSTITUTE literal-4 BY literal-5 makes literal-5 usable
      *> wherever literal-4 is documented - PICTURE, the SIGN clause, and the intrinsic functions SUM, LENGTH,
      *> SIGN and RANDOM, whose names are also reserved words the lexer tokenizes.
       >>COBOL-WORDS SUBSTITUTE "PICTURE" BY "LOOKS"
       >>COBOL-WORDS SUBSTITUTE "SUM" BY "TOTAL"
       >>COBOL-WORDS SUBSTITUTE "LENGTH" BY "LEN"
       >>COBOL-WORDS SUBSTITUTE "SIGN" BY "SGN"
       >>COBOL-WORDS SUBSTITUTE "RANDOM" BY "RND"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1372B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X LOOKS 9(3) VALUE 7.
       01 T PIC 99 VALUE 0.
       01 N PIC 99 VALUE 0.
       01 S PIC S9 SGN IS LEADING SEPARATE VALUE 0.
       01 W PIC X(7) VALUE "abcdefg".
       01 R PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X.
           MOVE FUNCTION TOTAL(1 2 3) TO T.
           DISPLAY T.
           MOVE FUNCTION LEN(W) TO N.
           DISPLAY N.
           MOVE FUNCTION SGN(-4) TO S.
           DISPLAY S.
           IF FUNCTION RND(5) < 1 MOVE "Y" TO R END-IF.
           DISPLAY R.
           GOBACK.
END PROGRAM PB1372B.
*>--- test
*> id: pb4309-cobol-words-substitute-intrinsic-name
*> rules: [GR-7.3.10.4-4]
*> portable: unverified
*>---
*> ISO 7.3.10.4 GR4 (kb/Work PB4309): after SUBSTITUTE "LENGTH" BY "SIZEOF", "the content of literal-4 shall no longer be
*> ... an intrinsic function name within this compilation group" and literal-5 is used where LENGTH is documented. FUNCTION
*> LENGTH is therefore refused, and the refusal (COBOL5776) names the SUBSTITUTE and the spelling that now denotes the
*> function. The accepted spelling is the pb1372_cobol_words_substitute_keyword_functions family's.
       >>COBOL-WORDS SUBSTITUTE "LENGTH" BY "SIZEOF"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4309SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION LENGTH(S).
           STOP RUN.
*>--- test
*> id: pb4589-cobol-words-substituted-receive-synonym-is-no-user-word
*> rules: [GR-7.3.10.4-4]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR4 (kb/Work PB4589): "When the SUBSTITUTE option is specified, the COBOL word that is the
*> content of literal-5 shall be used in any syntax where the COBOL word that is the content of literal-4 is
*> documented as required or optional."
*>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
*> 8.3.2.1 rule 1: "Reserved words shall not be used as user-defined words or system-names."
*>   cite.py: OK  §2023:8.3.2.1 SR1  (General)
*> RCV stands where the reserved word RECEIVE stood (8.9 reserves it at COBOL-2023), so it is not a user-defined word:
*> 01 RCV names no data item and the program is refused (COBOL0901). The source was accepted, the data item
*> named RECEIVE, because the directive had withdrawn RECEIVE from the reservation the synonym was asked of.
>>COBOL-WORDS SUBSTITUTE "RECEIVE" BY "RCV"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4589RV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RCV PIC X.
PROCEDURE DIVISION.
    MOVE "A" TO RCV
    STOP RUN.
*>--- test
*> id: pb4573-cobol-words-substituted-comma-withdrawn-from-decimal-point
*> rules: [GR-7.3.10.4-4, GR-12.3.7.4-14]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR4 (kb/Work PB4573): "When the SUBSTITUTE option is specified, the COBOL word that is the
*> content of literal-5 shall be used in any syntax where the COBOL word that is the content of literal-4 is
*> documented as required or optional. The COBOL word that is the content of literal-4 shall no longer be a reserved
*> word, a context-sensitive word, nor an intrinsic function name within this compilation group."
*>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
*> COMMA, substituted by CMA, is no longer the word DECIMAL-POINT IS COMMA (12.3.7.2) requires: the clause is written
*> with CMA, and this program, which writes COMMA, is refused. The refusal said the clause "is not available", which GR4 makes false (it
*> is available, written with literal-5); it now names the directive and the word to write.
       >>COBOL-WORDS SUBSTITUTE "COMMA" BY "CMA"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4573NC.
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
*>--- test
*> id: pb4573_cobol_words_substitute_comma_is_the_decimal_point_word
*> rules: [GR-7.3.10.4-4, GR-12.3.7.4-14]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR4 (kb/Work PB4573): "When the SUBSTITUTE option is specified, the COBOL word that is the
*> content of literal-5 shall be used in any syntax where the COBOL word that is the content of literal-4 is
*> documented as required or optional."
*>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
*> 12.3.7.2 general format: [ DECIMAL-POINT IS COMMA ]  (cite.py: OK  §2023:12.3.7.2 (General format)). The clause requires
*> the reserved word COMMA (8.9), so CMA, which SUBSTITUTE put in its place, is the word the clause is written with.
*> 12.3.7.4 GR14: "If the DECIMAL-POINT IS COMMA clause is specified, the functionality of the characters used to
*> represent the decimal separator and the grouping separator are exchanged."
*>   cite.py: OK  §2023:12.3.7.4 GR14  (General rules)
*> Why each leg can fail: DP is PIC 9,99 = one integer digit, the decimal point, two fractional digits; the literal
*> 1,5 is one and a half (GR14: the comma is the decimal separator). The item holds 1.50 and DISPLAY prints it in its
*> edited form, 1,50. If the clause were refused, the literal 1,5 and the picture 9,99 would be refused with it.
*> EXPECTED OUTPUT: 1,50
       >>COBOL-WORDS SUBSTITUTE "COMMA" BY "CMA"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4573SC.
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
END PROGRAM PB4573SC.
*>--- test
*> id: pb4589_cobol_words_substitute_synonym_of_commit_is_the_commit_statement
*> rules: [GR-7.3.10.4-4, GR-14.9.7.4-1]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR4 (kb/Work PB4589): "When the SUBSTITUTE option is specified, the COBOL word that is the
*> content of literal-5 shall be used in any syntax where the COBOL word that is the content of literal-4 is
*> documented as required or optional. The COBOL word that is the content of literal-4 may then be used as a
*> user-defined word".
*>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
*> So CMT is the COMMIT statement of 14.9.7, and COMMIT is a user-defined word, here the data item COMMIT.
*> 14.9.7.4 GR1: with no active APPLY COMMIT clause the statement "has the same effect as a CONTINUE statement with
*> no additional phrases" (pb137_commit_inert.cob cites it; cite.py: OK  §2023:14.9.7.4 GR1  (General rules)).
*> Why each leg can fail: CMT is reserved as the COMMIT statement's word (8.3.2.1 rule 1), so it is a statement that
*> ends the DISPLAY before it. Read as an operand, the retyped token's text COMMIT named the item and the line
*> showed "AC" (the item's value beside the literal) instead of "A". The item COMMIT still holds "C".
*> EXPECTED OUTPUT: A, then C.
>>COBOL-WORDS SUBSTITUTE "COMMIT" BY "CMT"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4589CM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 COMMIT PIC X VALUE "C".
PROCEDURE DIVISION.
    DISPLAY "A" CMT.
    DISPLAY COMMIT
    GOBACK.
END PROGRAM PB4589CM.
*>--- test
*> id: pb4573_cobol_words_substitute_symbol_is_the_currency_picture_word
*> rules: [GR-7.3.10.4-4, SR-12.3.7.3-23]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR4 (kb/Work PB4573): "When the SUBSTITUTE option is specified, the COBOL word that is the
*> content of literal-5 shall be used in any syntax where the COBOL word that is the content of literal-4 is
*> documented as required or optional."
*>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
*> 12.3.7.2 general format: [ CURRENCY SIGN IS literal-7 [ WITH PICTURE SYMBOL literal-8 ] ] ...
*>   cite.py: OK  §2023:12.3.7.2 (General format)  (the SIGN IS literal-7 line)
*> 12.3.7.3 SR23: "If the PICTURE SYMBOL phrase is specified, literal-7 is the currency string and literal-8 is the
*> associated currency symbol."
*> SYMBOL is a context-sensitive word (8.10, CURRENCY clause), so SUBSTITUTE may name it (7.3.10.3 SR3) and SYM is the
*> word the phrase is written with. The refusal of the withdrawn word SYMBOL names the directive (see
*> wiseowl/diagnostics/pb4573-cobol-words-undefined-symbol-withdrawn-from-currency-picture.json).
*> Why each leg can fail: with the clause bound, U is the currency symbol of the string "USD" (SR23), so PIC U9.99
*> is a fixed insertion of the currency string before the digits (13.18.40.5 r5) and 5.25 edits to USD5.25 (the same
*> derivation as pb4572's FU). If the clause were refused, U would be no picture symbol.
*> EXPECTED OUTPUT: FU=[USD5.25]
       >>COBOL-WORDS SUBSTITUTE "SYMBOL" BY "SYM"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4573SY.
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
END PROGRAM PB4573SY.
*>--- test
*> id: pb4239-cobol-words-substitute-synonym-of-extension-word-is-reserved
*> rules: [GR-7.3.10.4-4, SR-7.3.10.3-4]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.10.4 GR4 (cite.py --check 7.3.10.4 "the content of literal-4 shall no longer be a reserved word, a
*> context-sensitive word, nor an intrinsic function name within this compilation group" -> OK 4)): JSN replaces JSON, a
*> reserved word of this implementation (4.2.10 3; 8.3.2.1 1)), so JSN is reserved in its place and cannot be a data-name,
*> while JSON is freed. The refusal is at the use, and its sentence names the SUBSTITUTE and GR4 (review R1-1 of kb/Work PB4239).
       >>COBOL-WORDS SUBSTITUTE "JSON" BY "JSN"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4239E9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 JSN PIC X VALUE "C".
       PROCEDURE DIVISION.
           DISPLAY JSN.
           STOP RUN.
*>--- test
*> id: pb4488-cobol-words-synonym-of-locale-is-no-user-word
*> rules: [GR-7.3.10.4-4, SR-8.3.2.1-1]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR4 (kb/Work PB4488): "When the SUBSTITUTE
*> option is specified, the COBOL word that is the content of
*> literal-5 shall be used in any syntax where the COBOL word that is
*> the content of literal-4 is documented as required or optional."
*>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
*> LOCALE is a reserved word (8.9) the lexer has no token for. GR4
*> also ends its reservation ("shall no longer be a reserved word"),
*> so 01 LOCALE is a legal user-defined word here and stays legal;
*> LOC is the reserved word's replacement, so 01 LOC is refused
*> (8.3.2.1 rule 1). The program is refused for LOC alone.
*>   cite.py: OK  §2023:8.3.2.1 SR1  (General)
       >>COBOL-WORDS SUBSTITUTE "LOCALE" BY "LOC"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4488E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOCALE PIC X VALUE "D".
       01 LOC PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY LOC LOCALE.
           STOP RUN.
*>--- test
*> id: pb4572-cobol-words-substituted-exception-object-is-no-register
*> rules: [GR-7.3.10.4-4, SR-8.4.3.6.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.4 GR4 (kb/Work PB4572): "When the SUBSTITUTE option is specified, the COBOL word that is the
*> content of literal-5 shall be used in any syntax where the COBOL word that is the content of literal-4 is
*> documented as required or optional. The COBOL word that is the content of literal-4 shall no longer be a reserved
*> word, a context-sensitive word, nor an intrinsic function name within this compilation group."
*>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
*> EXCEPTION-OBJECT, substituted by EXO, is a user-defined word in this compilation group, so it is no longer the
*> predefined object reference of 8.4.3.6.3 SR2 and this program names a data item nobody declared (COBOL1639).
*> The register's spelling test read it as the register whatever the directive said.
       >>COBOL-WORDS SUBSTITUTE "EXCEPTION-OBJECT" BY "EXO"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4572NE.
       PROCEDURE DIVISION.
           IF EXCEPTION-OBJECT = NULL
              DISPLAY "NULL"
           END-IF
           STOP RUN.
