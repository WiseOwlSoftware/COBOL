*>--- conformance-case
*> id: external-type-through-a-type-below-level-1
*> rules: [GR-13.18.22.4-2, GR-13.18.57.4-1]
*> flag: {kind: syntax, at: {from: 2023}, why: "the data description that
*>    contains the external type has level-number 5, which the source text
*>    shows"}
*> control: GR-13_18_22_4-2
*> source-format: free
*>---
*> 13.18.22.4 GR2: "If the EXTERNAL clause is specified in a type declaration entry, any data description containing that
*> type declaration shall be at level-number 1." D is described as though T were coded in place (13.18.57.4 GR1), so it
*> is an external type, and C is at level 05.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTLV5.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T TYPEDEF EXTERNAL.
   05 X PIC X(4).
01 D TYPEDEF TYPE T.
01 G.
   05 C TYPE D. *> <<
PROCEDURE DIVISION.
    CONTINUE.
    STOP RUN.
