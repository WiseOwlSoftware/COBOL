*>--- conformance-case
*> id: cobol-words-substituted-symbol-withdrawn-from-currency-sign
*> rules: [GR-7.3.10.4-4]
*> flag: {kind: syntax, at: {from: 2023}, why: "The general format of the clause has a word
*>    that SYMBOL no longer is"}
*> control: pb4573_cobol_words_substitute_symbol_is_the_currency_picture_word
*> source-format: free
*>---
*> §2023:7.3.10.4 GR4: "the content of literal-4 shall no longer be a reserved word, a
*> context-sensitive word, nor an intrinsic function name within this compilation group."
*> SYMBOL is a context-sensitive word (§2023:8.10, the CURRENCY clause). Substituted by SYM, it is
*> no longer the word that the general format of the CURRENCY SIGN clause (§2023:12.3.7.2) has; the
*> control writes the clause with SYM.
*> Fails if the substitution adds SYM and withdraws a reserved word only, not a context-sensitive one.
       >>COBOL-WORDS SUBSTITUTE "SYMBOL" BY "SYM"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWSYMWD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U". *> <<
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FU PIC U9.99.
       PROCEDURE DIVISION.
           MOVE 5.25 TO FU
           DISPLAY "FU=[" FU "]"
           STOP RUN.
