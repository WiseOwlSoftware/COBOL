*>--- conformance-case
*> id: pb8222-phrase-word-of-another-function
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8222. TRAILING is a word of TRIM's format. The format of FUNCTION REVERSE is REVERSE ( argument-1 ), and an argument
*> is "an identifier, a literal, a boolean expression, or an arithmetic expression" (§2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8;
*> §2002:8.4.2.2.2 SR6), which a reserved word is not. The message names the function and cites the rule of the edition. The
*> control is pb8222_trailing_where_trim_prints_it.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8222A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION REVERSE(X TRAILING) TO S
    STOP RUN.
