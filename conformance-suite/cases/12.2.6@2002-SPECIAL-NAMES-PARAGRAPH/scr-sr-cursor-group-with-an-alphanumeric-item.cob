*>--- conformance-case
*> id: scr-sr-cursor-group-with-an-alphanumeric-item
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the CURSOR clause and the description of the group it names,
*>    whose second item is alphanumeric"}
*> control: scr-sr-cursor-group-with-an-alphanumeric-item-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:12.2.6.2 SR25: "Data-name-1 shall be described in the working-storage or local-storage section as either an
*> elementary unsigned integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric
*> group item consisting of two elementary unsigned integers of 3 digits described implicitly or explicitly as usage
*> display." A refusal: the item of the CURSOR clause is a group of an unsigned integer of 3 digits and an
*> alphanumeric item of 3 characters. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR29, §2023:12.3.7.3 SR29.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX006.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS. *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS. *> <<
    05  CUR-A PIC 9(3).
    05  CUR-B PIC X(3).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
