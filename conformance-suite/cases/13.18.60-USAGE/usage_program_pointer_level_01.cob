*>--- conformance-case
*> id: usage_program_pointer_level_01
*> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
*>    2002-SR-13.16.58.2-13, SR-13.18.60.3-19, 2002-SR-13.16.58.2-18,
*>    2014-SR-13.18.60.2-19]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.60.3 SR14: "A USAGE clause with the MESSAGE-TAG,
*> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or
*> PROGRAM-POINTER phrase may be specified only for an elementary
*> data item at level 1 or an elementary data item subordinate to
*> a type declaration that includes the STRONG phrase."
*> The control of pb183-usage-progptr-in-group: the same program
*> with the violation removed (the program-pointer is an
*> elementary item of level 1).
IDENTIFICATION DIVISION.
PROGRAM-ID. C5C019.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
       01 G.
   05 F PIC X(4).
PROCEDURE DIVISION.
MAIN.
    SET PP TO NULL.
    STOP RUN.
