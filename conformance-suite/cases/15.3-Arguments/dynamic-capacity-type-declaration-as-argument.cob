*>--- conformance-case
*> id: dynamic-capacity-type-declaration-as-argument
*> rules: [AR-15.3-p4, 2014-AR-15.3-p4]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: dynamic_capacity_type_declaration_as_argument_control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:15.3 p4 (§2014:15.3 p4): "If any function permits a type
*> declaration as an argument, the type declaration shall not describe a
*> variable-length group." TV describes one because a dynamic-capacity
*> table is subordinate to it (§2023:8.5.1.12). LENGTH permits a type-name.
*> Fails in a compiler that looks for a dynamic-length elementary item
*> only.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGDCTF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TV TYPEDEF.
    05 TV1 PIC X(3).
    05 TV2 PIC X(2) OCCURS DYNAMIC TO 5.
01 TF TYPEDEF.
    05 TF1 PIC X(3).
    05 TF2 PIC X(2) OCCURS 5.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(TV) TO E *> <<
    DISPLAY E
    STOP RUN.
