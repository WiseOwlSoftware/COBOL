*>--- conformance-case
*> id: cobol_words_reserve_leaves_other_paragraph_names
*> rules: [GR-7.3.10.4-5]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb8027-reserved-by-directive-paragraph-name:
*> the paragraph-name is another word than the one the directive
*> reserves (§2023:7.3.10.4 GR5).
>>COBOL-WORDS RESERVE "customer"
IDENTIFICATION DIVISION.
PROGRAM-ID. RC01RPAC.
PROCEDURE DIVISION.
CLIENT.
    DISPLAY "DONE"
    STOP RUN.
