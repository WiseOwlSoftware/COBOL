*>--- conformance-case
*> id: pb8028-synonym-of-reserved-word-is-no-system-name
*> rules: [GR-7.3.10.4-2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR2: literal-2 "shall be treated as a synonym for" literal-1, here the reserved word LOCALE, and
*> "Reserved words shall not be used as user-defined words or system-names" (§2023:8.3.2.1 SR1). The computer-name is
*> refused, COBOL0901; a word of the RESERVE option may stand there, GR5.
>>COBOL-WORDS EQUATE "LOCALE" WITH "LCL"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8028E.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. LCL.
PROCEDURE DIVISION.
    STOP RUN.
