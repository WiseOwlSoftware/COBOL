*>--- conformance-case
*> id: function-prototype-as-figurative-constant-control
*> rules: [2002-SR-11.4.2-1, 2014-SR-11.5.2-1, SR-11.5.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of function-prototype-as-figurative-constant: literal-1 is an alphanumeric literal.
IDENTIFICATION DIVISION.
FUNCTION-ID. P32FFK AS "P32FFX" IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING L RETURNING R.
END FUNCTION P32FFK.
IDENTIFICATION DIVISION.
PROGRAM-ID. P32FFKM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM P32FFKM.
