*>--- conformance-case
*> id: compilation-variable-name-of-64-characters
*> rules: [SR-8.3.2.1-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: compilation-variable-name-of-64-characters-control
*> source-format: free
*>---
*> §2023:8.3.2.1: "A COBOL word is a character-string of not more than 63 characters that forms" among others a
*> user-defined word. The compilation-variable-name of the DEFINE directive has 64 letters. Fails if the text of
*> a directive is scanned without the limit. The control has names of 63 letters.
IDENTIFICATION DIVISION.
PROGRAM-ID. M109E01.
>>DEFINE ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJKLMN AS 5 *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
