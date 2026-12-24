*>--- conformance-case
*> id: pb9182_lowest_algebraic_unsigned_float_edited
*> rules: [RV-15.58.4-1, 2014-RV-15.54.3-1, RV-15.58.4-2, 2014-RV-15.54.3-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:15.58.4 RV1 (§2014:15.54.3 RV1) asks its range condition "When argument-1 is a signed floating-point
*> numeric-edited item". An entry with no sign has no negative value, so LOWEST-ALGEBRAIC asks nothing of it and returns
*> its lowest value, zero (RV2), although its highest, 99999.9E+999, is beyond native arithmetic. HIGHEST-ALGEBRAIC of the
*> same entry is refused (pb66-algebraic-float-edited-range).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9182E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 9(5).9E+999.
PROCEDURE DIVISION.
MAIN.
    IF FUNCTION LOWEST-ALGEBRAIC(F) = 0 DISPLAY "ZERO" ELSE DISPLAY "NOT ZERO" END-IF
    STOP RUN.
