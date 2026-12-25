*>--- conformance-case
*> id: pb495-inherited-usage-forbids-picture-ok
*> rules: [GR-13.18.60.4-1, 2014-SR-13.16.2-8, 2014-GR-13.18.60.3-1,
*>    SR-13.16.3-8, 2002-SR-13.14.2-8]
*> accept: {from: 2002}
*> requires: [A.3-16]
*> source-format: free
*>---
*> The control of pb495-inherited-usage-forbids-picture: A has the
*> usage of G and no PICTURE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB495B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-LONG.
   05 A.
PROCEDURE DIVISION.
    DISPLAY "X".
    STOP RUN.
