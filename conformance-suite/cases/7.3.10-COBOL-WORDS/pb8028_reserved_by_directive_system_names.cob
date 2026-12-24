*>--- conformance-case
*> id: pb8028_reserved_by_directive_system_names
*> rules: [GR-7.3.10.4-5]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.10.4 GR5: "When the RESERVE option is used, then the content of literal-6 shall not be used as a
*> user-defined word within this compilation group." A computer-name, a device-name, a feature-name, a switch-name and a
*> code-name are system-names (§2023:8.3.2.3.1), and "a given word may be used as a system-name and as a user-defined
*> word" (§2023:8.3.2.1 SR4), so the program uses each reserved word as the system-name it is. FARADAY is a word no list
*> of the standard holds; ENTER is a word COBOL-85 reserved and COBOL-2023 does not.
>>COBOL-WORDS RESERVE "FARADAY"
>>COBOL-WORDS RESERVE "ENTER"
>>COBOL-WORDS RESERVE "sysout"
>>COBOL-WORDS RESERVE "C01"
>>COBOL-WORDS RESERVE "SWITCH-1"
>>COBOL-WORDS RESERVE "ASCII"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8028A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. FARADAY.
OBJECT-COMPUTER. ENTER.
SPECIAL-NAMES.
    ALPHABET AL IS ASCII
    SWITCH-1 IS SWA ON STATUS IS SW-ON
    C01 IS TOP-OF-FORM
    SYSOUT IS MYDEV.
PROCEDURE DIVISION.
    DISPLAY "HI" UPON MYDEV
    SET SWA TO ON
    IF SW-ON DISPLAY "ON" UPON MYDEV END-IF
    STOP RUN.
