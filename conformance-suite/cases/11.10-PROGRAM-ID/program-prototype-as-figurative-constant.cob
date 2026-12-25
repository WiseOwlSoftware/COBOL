*>--- conformance-case
*> id: program-prototype-as-figurative-constant
*> rules: [SR-11.10.3-1, 2014-SR-11.10.2-1, 2002-SR-11.9.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: program-prototype-as-figurative-constant-control
*> source-format: free
*>---
*> §2002:11.9.2 SR1, one of the rules for ALL FORMATS: "Literal-1 shall be an alphanumeric literal or a national literal
*> and shall not be a figurative constant." (§2014:11.10.2 SR1 and §2023:11.10.3 SR1 forbid a zero-length literal too.)
*> The marked line is of the prototype format.
*> Fails if literal-1 is looked at in the definition format only.
IDENTIFICATION DIVISION.
PROGRAM-ID. P32PF AS SPACE IS PROTOTYPE. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
PROCEDURE DIVISION USING L.
END PROGRAM P32PF.
IDENTIFICATION DIVISION.
PROGRAM-ID. P32PFM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM P32PFM.
