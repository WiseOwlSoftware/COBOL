*>--- conformance-case
*> id: function-prototype-as-figurative-constant
*> rules: [2002-SR-11.4.2-1, 2014-SR-11.5.2-1, SR-11.5.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: function-prototype-as-figurative-constant-control
*> source-format: free
*>---
*> §2002:11.4.2 SR1: "Literal-1 shall be an alphanumeric literal or a national literal and shall not be a figurative
*> constant." (§2014:11.5.2 SR1 and §2023:11.5.3 SR1 forbid a zero-length literal too.) The marked line is of the
*> prototype format.
*> Fails if literal-1 is looked at in the definition format only.
IDENTIFICATION DIVISION.
FUNCTION-ID. P32FF AS SPACE IS PROTOTYPE. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING L RETURNING R.
END FUNCTION P32FF.
IDENTIFICATION DIVISION.
PROGRAM-ID. P32FFM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM P32FFM.
