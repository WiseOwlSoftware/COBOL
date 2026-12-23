*>--- conformance-case
*> id: returning-item-below-level-1
*> rules: [SR-14.2.2-5, 2002-SR-14.1.2-5, 2014-SR-14.2.2-5]
*> source-format: free
*> portable: unverified
*>---
*> 14.2.2 SR5 (2002 14.1.2 SR5, 2014 14.2.2 SR5): "Data-name-2 shall be defined as a
*> level 01 entry or level 77 entry in the linkage section."  A is in the linkage section
*> but at level 05.  The refusal shall cite SR5, not SR1 (SR1 is the rule of data-name-1).
IDENTIFICATION DIVISION.
PROGRAM-ID. RC16RT.
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 A PIC X.
PROCEDURE DIVISION RETURNING A.
MAIN-P.
    GOBACK.
