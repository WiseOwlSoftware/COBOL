*>--- conformance-case
*> id: computer-name-of-64-characters
*> rules: [SR-8.3.2.1-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: computer-name-of-64-characters-control
*> source-format: free
*>---
*> §2023:8.3.2.1: "A COBOL word is a character-string of not more than 63 characters that forms" one of six kinds
*> of word, "a system-name" among them. The computer-name, a system-name, has 64 characters. Fails if the length is
*> checked of user-defined words only.
IDENTIFICATION DIVISION.
PROGRAM-ID. SYSN64.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. ABCDEFGHI1-ABCDEFGHI2-ABCDEFGHI3-ABCDEFGHI4-ABCDEFGHI5-ABCDEFGHI.  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
