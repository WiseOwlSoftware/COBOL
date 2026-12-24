*>--- conformance-case
*> id: pb9186_constant_as_set_capacity
*> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> The control of the pb9186 refusals of SET. A constant within the bounds of §2023:14.9.39.3 SR30 (§2014:14.9.35.2 SR30) sets the
*> capacity its literal sets: 1, the minimum itself, then 1 + 1, then 9, the expected capacity.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K1 CONSTANT AS 1.
01 K9 CONSTANT AS 4 + 5.
01 T.
   05 E PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 9.
PROCEDURE DIVISION.
MAIN-P.
    SET C TO K1
    IF C = 1 DISPLAY "TO 1" ELSE DISPLAY "WRONG" END-IF
    SET C UP BY K1
    IF C = 2 DISPLAY "UP BY 1" ELSE DISPLAY "WRONG" END-IF
    SET C TO K9
    IF C = 9 DISPLAY "TO 9" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
