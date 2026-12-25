*>--- conformance-case
*> id: function-prototype-as-zero-length-literal
*> rules: [SR-11.5.3-1, 2014-SR-11.5.2-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: function-prototype-as-zero-length-literal-control
*> source-format: free
*>---
*> §2023:11.5.3 SR1 (§2014:11.5.2 SR1): "Literal-1 shall be an alphanumeric literal or a national literal and shall
*> be neither a figurative constant nor a zero-length literal." The marked line is of the prototype format.
*> Fails if literal-1 is looked at in the definition format only.
IDENTIFICATION DIVISION.
FUNCTION-ID. X5FPZ AS "" IS PROTOTYPE. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING L RETURNING R.
END FUNCTION X5FPZ.
IDENTIFICATION DIVISION.
PROGRAM-ID. X5FPZM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM X5FPZM.
