*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb250-cobol-words-undefined-keyword-syntax-withdrawn
*> rules: [FMT-15.94.2]
*> portable: unverified
*>---
*> ISO 7.3.10.4 GR3 (kb/Work PB250): when the UNDEFINE option is specified, the COBOL word that is the
*> content of literal-3 "shall no longer be reserved or restricted in any way ... and any syntax requiring
*> the use of the COBOL word that is the content of literal-3 shall not be available for use in this
*> compilation group". ANYCASE is withdrawn here and NOTHING is declared under that name, so the word in
*> the argument list is an undefined user-defined word and the reference identifies no resource
*> (ISO 8.4.2.1). Before the fix the compiler still read it as the 15.94.2 keyword and compiled clean,
*> silently turning on case-insensitive currency matching the program had withdrawn.
       >>COBOL-WORDS UNDEFINE "ANYCASE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB250CWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(9) VALUE "usd123.45".
       01 T PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-NUMVAL-C(S "USD" ANYCASE) TO T
           DISPLAY "TEST=" T
           STOP RUN.
*>--- test
*> id: pb250-test-numvalc-locale-and-argument2-are-alternatives
*> rules: [FMT-15.94.2]
*> portable: unverified
*>---
*> ISO 15.94.2 + 5.2.6.2 (kb/Work PB250 - the stack-exclusion negative FMT-15.94.2 owed under its OWN name;
*> only the NUMVAL-C twin existed, at negative/pb60-numvalc-anycase-position.cob). The general format puts
*> `LOCALE [ locale-name-1 ]` and `argument-2` in one bracketed STACK, and 5.2.6.2 says brackets enclosing
*> alternatives mean "the syntax element contained within the brackets or one of the alternatives contained
*> within the brackets may be explicitly specified" - ONE of them, never both. Writing an explicit currency
*> string AND the LOCALE keyword is therefore not a legal shape of this format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB250STK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-NUMVAL-C("USD1,234.56" "USD" LOCALE US) TO T
           DISPLAY "T=" T
           STOP RUN.
*>--- test
*> id: pb250_cobol_words_phrase_word_equate
*> rules: [FMT-15.94.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB250 - >>COBOL-WORDS reaches a keyword the lexer does NOT tokenize.
      *> ANYCASE is an ISO 8.9 RESERVED word, yet CobolExpressions.g4 leaves it a plain IDENTIFIER so the
      *> 15.68.2 / 15.94.2 phrase parses as ordinary arguments - so the post-lex token retype cannot reach
      *> it and only the by-name resolution can. 7.3.10.4 GR2: the EQUATEd literal-2 "may be used in any
      *> syntax requiring the use of the reserved word ... that is the content of literal-1".
      *> Before the fix EITHER-CASE bound as a THIRD operand and the arity check rejected this program.
       >>COBOL-WORDS EQUATE "ANYCASE" WITH "EITHER-CASE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB250CWA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(9) VALUE "usd123.45".
       01 T PIC 9.
       01 V PIC S9(5)V99.
       PROCEDURE DIVISION.
       MAIN.
      *> 15.68.3 4)f) - ANYCASE makes the currency-string match case-insensitive, so the upper-case
      *> argument-2 "USD" matches the lower-case "usd" written in S. 15.94.4 1)a) - argument-1 then
      *> conforms, so TEST-NUMVAL-C returns 0; NUMVAL-C returns the numeric value 123.45.
           MOVE FUNCTION TEST-NUMVAL-C(S "USD" EITHER-CASE) TO T
           DISPLAY "TEST=" T
           COMPUTE V = FUNCTION NUMVAL-C(S "USD" EITHER-CASE)
           IF V = 123.45
               DISPLAY "VALUE OK"
           ELSE
               DISPLAY "VALUE BAD"
           END-IF
      *> The canonical spelling is GONE for this compilation group only in the SUBSTITUTE case; EQUATE
      *> leaves literal-1 reserved (GR2 says nothing about removing it), so ANYCASE still works here.
           MOVE FUNCTION TEST-NUMVAL-C(S "USD" ANYCASE) TO T
           DISPLAY "CANON=" T
           GOBACK.
END PROGRAM PB250CWA.
*>--- test
*> id: pb250_cobol_words_phrase_word_undefine
*> rules: [FMT-15.94.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB250 - the other direction. 7.3.10.4 GR3: an UNDEFINE'd word "shall no longer be
      *> reserved or restricted in any way, and may be used as a user-defined intrinsic name, data-name or
      *> any other user-defined word, and any syntax requiring the use of the COBOL word that is the
      *> content of literal-3 shall not be available for use in this compilation group".
      *> Before the fix ANYCASE was still eaten as the keyword by its raw text: the compiler turned on
      *> case-insensitive matching and injected the compilation-unit currency instead of using the named
      *> item as argument-2 - a WRONG ANSWER with no diagnostic.
       >>COBOL-WORDS UNDEFINE "ANYCASE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB250CWU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S       PIC X(9) VALUE "usd123.45".
       01 ANYCASE PIC X(3) VALUE "usd".
       01 T PIC 9.
       01 V PIC S9(5)V99.
       PROCEDURE DIVISION.
       MAIN.
      *> ANYCASE is the user's data item now, so it is ARGUMENT-2 - the currency string "usd". No ANYCASE
      *> keyword is written, so 15.68.3 4)f) does not apply and the match is case-SENSITIVE; "usd" matches
      *> the "usd" in S exactly, argument-1 conforms, and 15.94.4 1)a) returns 0 with the value 123.45.
           MOVE FUNCTION TEST-NUMVAL-C(S ANYCASE) TO T
           DISPLAY "TEST=" T
           COMPUTE V = FUNCTION NUMVAL-C(S ANYCASE)
           IF V = 123.45
               DISPLAY "VALUE OK"
           ELSE
               DISPLAY "VALUE BAD"
           END-IF
           DISPLAY "ITEM=" ANYCASE
           GOBACK.
END PROGRAM PB250CWU.
*>--- test
*> id: pb250_test_numvalc_remaining_shapes
*> rules: [FMT-15.94.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB250 - the three TEST-NUMVAL-C shapes the FMT-15.94.2 inventory row recorded as still
      *> owed. 15.94.2's general format is `FUNCTION TEST-NUMVAL-C ( argument-1 [ LOCALE [ locale-name-1 ]
      *> | argument-2 ] [ ANYCASE ] )` - a bracketed OPTIONAL stack of two ALTERNATIVES plus an orthogonal
      *> optional ANYCASE (5.2.6.2), so eight shapes are legal. Five were already covered by
      *> 2002/intrinsics_test_validators and 2002/pb64t6_numvalc_locale; these are the other three.
      *> 15.94.4 1)a): the returned value is 0 when argument-1 conforms to the NUMVAL-C argument rules.
      *> The pinned CURRENT locale is the same harness invariant pb64t6_numvalc_locale documents
      *> (decimal '.', grouping ','), and US is en-US whose int_curr_symbol is "USD" (15.68.3 5) b.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB250SHP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
      *> SHAPE 2 of 8 - argument-1 ANYCASE, with NEITHER argument-2 nor LOCALE. 15.68.3 3) then supplies the
      *> one currency string of the compilation unit (no SPECIAL-NAMES CURRENCY clause here, so the default
      *> currency sign '$'), and 15.68.3 4) f)'s case fold is a no-op on a sign with no case: the argument
      *> conforms and 15.94.4 1)a) returns 0.
           MOVE FUNCTION TEST-NUMVAL-C("$1,234.56" ANYCASE) TO T
           IF T = 0 DISPLAY "A1CASE OK" ELSE DISPLAY "A1CASE BAD " T END-IF
      *> SHAPE 6 of 8 - argument-1 LOCALE ANYCASE, the bare LOCALE keyword with ANYCASE straight after it.
      *> The word following LOCALE is ANYCASE, so it is NOT consumed as locale-name-1 and the current locale
      *> applies. "1,234.56" carries no currency string for the fold to touch, so it conforms: 0.
           MOVE FUNCTION TEST-NUMVAL-C("1,234.56" LOCALE ANYCASE) TO T
           IF T = 0 DISPLAY "LOCCASE OK" ELSE DISPLAY "LOCCASE BAD " T END-IF
      *> SHAPE 8 of 8 - argument-1 LOCALE locale-name-1 ANYCASE, all four elements. Under en-US the
      *> international currency string is "USD"; the argument spells it "usd", so ONLY 15.68.3 4) f)'s fold
      *> makes it match. pb64t6_numvalc_locale pins the contrast at the same data: without ANYCASE this same
      *> call returns 1 (the 'u' is the first character in error), and NUMVAL-C with ANYCASE returns 1234.56.
           MOVE FUNCTION TEST-NUMVAL-C("usd1,234.56" LOCALE US ANYCASE) TO T
           IF T = 0 DISPLAY "LOCNAMECASE OK" ELSE DISPLAY "LOCNAMECASE BAD " T END-IF
           GOBACK.
END PROGRAM PB250SHP.
