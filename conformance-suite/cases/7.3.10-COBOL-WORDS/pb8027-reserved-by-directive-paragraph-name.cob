*>--- conformance-case
*> id: pb8027-reserved-by-directive-paragraph-name
*> rules: [GR-7.3.10.4-5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR5: "When the RESERVE option is used, then the content of literal-6 shall not be used as a
*> user-defined word within this compilation group." The paragraph-name is refused, COBOL0901, and the message names
*> the directive: §2023:8.9 does not list the word.
>>COBOL-WORDS RESERVE "customer"
IDENTIFICATION DIVISION.
PROGRAM-ID. RC01RPAR.
PROCEDURE DIVISION.
CUSTOMER.
    STOP RUN.
