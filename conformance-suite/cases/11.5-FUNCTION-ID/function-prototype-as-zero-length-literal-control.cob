*>--- conformance-case
*> id: function-prototype-as-zero-length-literal-control
*> rules: [SR-11.5.3-1, 2014-SR-11.5.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of function-prototype-as-zero-length-literal: the literal has characters.
IDENTIFICATION DIVISION.
FUNCTION-ID. X5FPZK AS "X5FPZX" IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING L RETURNING R.
END FUNCTION X5FPZK.
IDENTIFICATION DIVISION.
PROGRAM-ID. X5FPZKM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM X5FPZKM.
