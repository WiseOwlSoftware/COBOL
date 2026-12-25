*>--- conformance-case
*> id: prototype-after-an-interface-control
*> rules: [SR-10.6.2-1, 2014-SR-10.6.2-1, 2002-SR-10.5.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of prototype-after-an-interface: the same source units, the prototype first.
IDENTIFICATION DIVISION.
PROGRAM-ID. PAIKP IS PROTOTYPE.
PROCEDURE DIVISION.
END PROGRAM PAIKP.
IDENTIFICATION DIVISION.
INTERFACE-ID. PAIKI.
END INTERFACE PAIKI.
IDENTIFICATION DIVISION.
PROGRAM-ID. PAIKM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM PAIKM.
