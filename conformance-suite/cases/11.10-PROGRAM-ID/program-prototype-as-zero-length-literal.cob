*>--- conformance-case
*> id: program-prototype-as-zero-length-literal
*> rules: [SR-11.10.3-1, 2014-SR-11.10.2-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: program-prototype-as-zero-length-literal-control
*> source-format: free
*>---
*> §2023:11.10.3 SR1 (§2014:11.10.2 SR1), one of the rules for ALL FORMATS: "Literal-1 shall be an alphanumeric
*> literal or a national literal and shall be neither a figurative constant nor a zero-length literal." The marked
*> line is of the prototype format.
*> Fails if literal-1 is looked at in the definition format only.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31PZ AS "" IS PROTOTYPE. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
PROCEDURE DIVISION USING L.
END PROGRAM P31PZ.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31PZM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM P31PZM.
