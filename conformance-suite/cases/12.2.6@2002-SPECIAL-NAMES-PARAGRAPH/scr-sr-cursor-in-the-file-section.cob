*>--- conformance-case
*> id: scr-sr-cursor-in-the-file-section
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the CURSOR clause and the description of the item it names, which
*>    is in the file section"}
*> control: scr-sr-cursor-in-the-file-section-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR25: "Data-name-1 shall be described in the working-storage or local-storage section as either an
*> elementary unsigned integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric
*> group item consisting of two elementary unsigned integers of 3 digits described implicitly or explicitly as usage
*> display." A refusal: the item of the CURSOR clause, an unsigned integer of 6 digits, is the record of a file,
*> described in the file section. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR29, §2023:12.3.7.3 SR29.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX103.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS. *> <<
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SRX103.DAT".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  CUR-POS PIC 9(6). *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
