*>--- conformance-case
*> id: compilation-variable-name-of-64-characters-control
*> rules: [SR-8.3.2.1-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of compilation-variable-name-of-64-characters: two names of 63 letters, which differ in the last
*> one, are two compilation variables. Fails if such a name is refused by the limit of an earlier edition, or
*> cut.
IDENTIFICATION DIVISION.
PROGRAM-ID. M109E02.
>>DEFINE ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJKLM AS 5
>>DEFINE ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJKLN AS 6
PROCEDURE DIVISION.
MAIN-P.
>>IF ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJKLM = 5
    DISPLAY "FIVE"
>>END-IF
>>IF ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJKLN = 6
    DISPLAY "SIX"
>>END-IF
    STOP RUN.
