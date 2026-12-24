*>--- conformance-case
*> id: pb9186-zero-constant-as-set-capacity
*> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.39.3 SR30 (§2014:14.9.35.2 SR30): integer-1 "shall be not less than the minimum capacity defined in the
*> corresponding OCCURS clause". K stands for the literal 0, "as if literal-1 ... were written where constant-name-1 is
*> written" (§2023:13.10.4 GR1), and the minimum is 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186Z.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 0.
01 T.
   05 E PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 9.
PROCEDURE DIVISION.
MAIN-P.
    SET C TO K
    STOP RUN.
