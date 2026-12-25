*>--- conformance-case
*> id: scr-sr-crt-status-of-5-characters
*> rules: [2002-SR-12.2.6.2-26, 2014-SR-12.3.6.2-30, SR-12.3.7.3-30]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the CRT STATUS clause and the description of the item it names,
*>    which has 5 characters"}
*> control: scr-sr-crt-status-of-5-characters-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR26: "Data-name-2 shall be described in the working-storage or local-storage section as an
*> alphanumeric data item 4 characters in length." A refusal: the item of the CRT STATUS clause has 5 characters, one
*> more than the rule allows. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR30, §2023:12.3.7.3 SR30.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX056.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST. *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CRT-ST PIC X(5). *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
