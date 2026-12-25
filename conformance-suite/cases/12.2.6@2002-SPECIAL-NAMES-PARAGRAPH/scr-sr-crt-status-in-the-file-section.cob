*>--- conformance-case
*> id: scr-sr-crt-status-in-the-file-section
*> rules: [2002-SR-12.2.6.2-26, 2014-SR-12.3.6.2-30, SR-12.3.7.3-30]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the CRT STATUS clause and the description of the item it names,
*>    which is in the file section"}
*> control: scr-sr-crt-status-in-the-file-section-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR26: "Data-name-2 shall be described in the working-storage or local-storage section as an
*> alphanumeric data item 4 characters in length." A refusal: the item of the CRT STATUS clause, an alphanumeric item
*> of 4 characters, is the record of a file, described in the file section. Nothing else in the program is wrong. A
*> compiler that accepts it fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR30, §2023:12.3.7.3 SR30.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX104.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST. *> <<
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SRX104.DAT".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  CRT-ST PIC X(4). *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
