*>--- conformance-case
*> id: scr-sr-cursor-group-with-a-signed-integer
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the CURSOR clause and the description of the group it names,
*>    whose second integer is signed"}
*> control: scr-sr-cursor-group-with-a-signed-integer-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR25: "Data-name-1 shall be described in the working-storage or local-storage section as either an
*> elementary unsigned integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric
*> group item consisting of two elementary unsigned integers of 3 digits described implicitly or explicitly as usage
*> display." A refusal: the item of the CURSOR clause is a group of two integers of 3 digits, and the second of them
*> is signed. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR29, §2023:12.3.7.3 SR29.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX054.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS. *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS. *> <<
    05  CUR-L PIC 9(3).
    05  CUR-C PIC S9(3).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
