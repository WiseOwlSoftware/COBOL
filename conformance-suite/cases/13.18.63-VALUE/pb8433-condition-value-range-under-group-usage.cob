*>--- conformance-case
*> id: pb8433-condition-value-range-under-group-usage
*> rules: [SR-13.18.63.3-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8433 - a condition-name literal outside the range of the usage a group gives.
*>
*> ISO §2023:13.18.63.3 SR2: "If the category of the subject of the entry is numeric, all literals in the VALUE
*> clause shall be numeric and shall be permissible values within the range indicated by the PICTURE clause or the
*> USAGE clause". The usage is the group's (§2023:13.18.60.4 GR1), and 999 is outside the range of a signed
*> BINARY-CHAR item, -128 through 127.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8433C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-CHAR.
   05 A.
      88 A-C VALUE 1 THRU 999.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
