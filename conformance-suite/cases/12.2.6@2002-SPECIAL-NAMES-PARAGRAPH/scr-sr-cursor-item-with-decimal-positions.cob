*>--- conformance-case
*> id: scr-sr-cursor-item-with-decimal-positions
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the CURSOR clause and the description of the item it names,
*>    which is no integer"}
*> control: scr-sr-cursor-item-with-decimal-positions-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:12.2.6.2 SR25: "Data-name-1 shall be described in the working-storage or local-storage section as either an
*> elementary unsigned integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric
*> group item consisting of two elementary unsigned integers of 3 digits described implicitly or explicitly as usage
*> display." A refusal: the item of the CURSOR clause is unsigned, has 6 digits and is of usage display, and two of
*> the digits are decimal positions, so it is no integer. Nothing else in the program is wrong. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR29, §2023:12.3.7.3 SR29.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX004.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS. *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(4)V99. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
