*>--- conformance-case
*> id: program-prototype-as-zero-length-literal-control
*> rules: [SR-11.10.3-1, 2014-SR-11.10.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of program-prototype-as-zero-length-literal: the literal has characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31PZK AS "P31PZX" IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
PROCEDURE DIVISION USING L.
END PROGRAM P31PZK.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31PZKM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM P31PZKM.
