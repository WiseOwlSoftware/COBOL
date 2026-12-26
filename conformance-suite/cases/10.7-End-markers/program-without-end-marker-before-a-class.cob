*>--- conformance-case
*> id: program-without-end-marker-before-a-class
*> rules: [2002-SR-10.6.2-1, 2014-SR-10.7.2-1, SR-10.7.3-1]
*> flag: {kind: syntax, at: {from: 2002}, unclosed: "the program definition has no END PROGRAM marker"}
*> control: program-without-end-marker-before-a-class-control
*> source-format: free
*>---
*> §2023:10.7.3 SR1 (§2014:10.7.2 SR1, §2002:10.6.2 SR1): "An end marker shall be present in every source unit that
*> contains, is contained in, or precedes another source unit." The source unit that follows the program is a class
*> definition, which no program can contain.
*> Fails if END PROGRAM is optional, as its brackets in the format print it, unless another program follows.
IDENTIFICATION DIVISION. *> <<
PROGRAM-ID. NOENDP.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
IDENTIFICATION DIVISION.
CLASS-ID. NOENDC.
END CLASS NOENDC.
