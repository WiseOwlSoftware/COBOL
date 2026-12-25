*>--- conformance-case
*> id: pb8027-reserved-by-directive-paragraph-name
*> rules: [GR-7.3.10.4-5]
*> flag: {kind: syntax, at: {from: 2023}, why: "A reserved word
*>    is no user-defined word, by item 1 of the clause on COBOL
*>    words"}
*> control: cobol_words_reserve_leaves_other_paragraph_names
*> source-format: free
*>---
*> §2023:7.3.10.4 GR5: "When the RESERVE option is used, then the
*> content of literal-6 shall not be used as a user-defined word
*> within this compilation group." The marked line has the word
*> as a paragraph-name.
*> Fails if the marked line is accepted in silence, as by a
*> compiler that looks for the word only where a data item is
*> described.
>>COBOL-WORDS RESERVE "customer"
IDENTIFICATION DIVISION.
PROGRAM-ID. RC01RPAR.
PROCEDURE DIVISION.
CUSTOMER. *> <<
    DISPLAY "DONE"
    STOP RUN.
