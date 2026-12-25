*>--- conformance-case
*> id: usage_pointer_level_01
*> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
*>    2002-SR-13.16.58.2-13, SR-13.18.60.3-18, 2002-SR-13.16.58.2-17,
*>    2014-SR-13.18.60.2-18]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.60.3 SR14: "A USAGE clause with the MESSAGE-TAG,
*> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or
*> PROGRAM-POINTER phrase may be specified only for an elementary
*> data item at level 1 or an elementary data item subordinate to
*> a type declaration that includes the STRONG phrase."
*> The control of pb183-usage-pointer-in-group: the same program
*> with the violation removed (the pointer is an elementary item
*> of level 1).
IDENTIFICATION DIVISION.
PROGRAM-ID. C5C017.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE POINTER.
       01 G.
   05 F PIC X(4).
PROCEDURE DIVISION.
MAIN.
    SET P TO NULL.
    STOP RUN.
