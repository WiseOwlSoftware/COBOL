*>--- conformance-case
*> id: pb894-prototype-after-definition-control
*> rules: [SR-10.6.2-1, 2014-SR-10.6.2-1, 2002-SR-10.5.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb894-prototype-after-definition: the same source units, the prototype first.
IDENTIFICATION DIVISION.
PROGRAM-ID. PGNKP IS PROTOTYPE.
PROCEDURE DIVISION.
END PROGRAM PGNKP.
IDENTIFICATION DIVISION.
PROGRAM-ID. PGNKM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM PGNKM.
