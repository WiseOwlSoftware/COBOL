*>--- conformance-case
*> id: program-prototype-as-figurative-constant-control
*> rules: [SR-11.10.3-1, 2014-SR-11.10.2-1, 2002-SR-11.9.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of program-prototype-as-figurative-constant: literal-1 is an alphanumeric literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. P32PFK AS "P32PFX" IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
PROCEDURE DIVISION USING L.
END PROGRAM P32PFK.
IDENTIFICATION DIVISION.
PROGRAM-ID. P32PFKM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM P32PFKM.
