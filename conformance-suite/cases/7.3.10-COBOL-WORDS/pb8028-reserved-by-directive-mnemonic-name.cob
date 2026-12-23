*>--- conformance-case
*> id: pb8028-reserved-by-directive-mnemonic-name
*> rules: [GR-7.3.10.4-5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR5: literal-6 "shall not be used as a user-defined word". SYSOUT is written as a device-name, which is
*> a system-name and legal, and then as the mnemonic-name of the next entry, which is a user-defined word (§2023:8.3.2.2)
*> and refused, COBOL0901.
>>COBOL-WORDS RESERVE "SYSOUT"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8028C.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYSOUT IS MYDEV
    CONSOLE IS SYSOUT.
PROCEDURE DIVISION.
    DISPLAY "HI" UPON SYSOUT
    STOP RUN.
