*>--- conformance-case
*> id: dynamic_capacity_type_declaration_as_argument_control
*> rules: [AR-15.3-p4, 2014-AR-15.3-p4]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> The control of dynamic-capacity-type-declaration-as-argument: the marked
*> line names the type TF, whose table has a fixed capacity: 3 + 5 * 2 is
*> 13.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGDCTC.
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
    MOVE FUNCTION LENGTH(TF) TO E *> <<
    DISPLAY E
    STOP RUN.
