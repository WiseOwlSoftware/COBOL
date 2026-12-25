*>--- conformance-case
*> id: pb495-inherited-usage-forbids-picture-control
*> rules: [GR-13.18.60.4-1, 2014-SR-13.16.2-8, 2014-GR-13.18.60.3-1, SR-13.16.3-8, 2002-SR-13.14.2-8,
*>    2002-GR-13.16.58.3-1]
*> accept: {from: 2002}
*> requires: [A.3-16]
*> source-format: free
*>---
*> The control of pb495-inherited-usage-forbids-picture: A has no PICTURE clause, and needs none, because its usage
*> comes from the group.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB495BC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-LONG.
   05 A.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
