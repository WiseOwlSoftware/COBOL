*>--- conformance-case
*> id: pb3129-type-pointer-in-weak-group
*> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
*>    2002-SR-13.16.58.2-13]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb3129-type-pointer-in-weak-group-control
*> source-format: free
*>---
*> §2023:13.18.60.3 SR14: a USAGE clause with the PROGRAM-POINTER phrase "may
*> be specified only for an elementary data item at level 1 or an elementary
*> data item subordinate to a type declaration that includes the STRONG
*> phrase" (§2014:13.18.60.2 SR14, §2002:13.16.58.2 SR13). §2023:13.18.57.4
*> GR1: "The effect of the TYPE clause is as though the data description
*> identified by type-name-1 had been coded in place of the TYPE clause", so
*> A is a program-pointer in the ordinary group G.
*> Fails if the compiler looks only at a USAGE clause the entry itself has.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3129NEG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PT IS TYPEDEF USAGE PROGRAM-POINTER.
01 G.
   05 A TYPE PT. *> <<
   05 X PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
