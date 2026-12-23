*>--- conformance-case
*> id: pb8027-reserved-by-directive-index-name
*> rules: [GR-7.3.10.4-5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR5: "When the RESERVE option is used, then the content of literal-6 shall not be used as a
*> user-defined word within this compilation group." The index-name is refused, COBOL0901, and the message names the
*> directive: §2023:8.9 does not list the word.
>>COBOL-WORDS RESERVE "FOO"
IDENTIFICATION DIVISION.
PROGRAM-ID. RC01RIDX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC 9 OCCURS 3 INDEXED FOO.
PROCEDURE DIVISION.
    STOP RUN.
