*>--- conformance-case
*> id: pb4573-cobol-words-substituted-comma-withdrawn-from-decimal-point
*> rules: [GR-7.3.10.4-4, GR-12.3.7.4-14]
*> flag: {kind: syntax, at: {from: 2023}, why: "The general format of the clause has a word
*>    that COMMA no longer is"}
*> control: pb4573_cobol_words_substitute_comma_is_the_decimal_point_word
*> source-format: free
*>---
*> §2023:7.3.10.4 GR4: "the content of literal-4 shall no longer be a reserved word, a
*> context-sensitive word, nor an intrinsic function name within this compilation group."
*> COMMA, substituted by CMA, is no longer the word that the general format of the DECIMAL-POINT
*> clause (§2023:12.3.7.2) has; the control writes the clause with CMA.
*> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS SUBSTITUTE "COMMA" BY "CMA"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4573SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA. *> <<
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP PIC 9,99 VALUE 1,5.
       PROCEDURE DIVISION.
           DISPLAY DP
           STOP RUN.
