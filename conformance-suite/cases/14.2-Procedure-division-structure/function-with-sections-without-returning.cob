*>--- conformance-case
*> id: function-with-sections-without-returning
*> rules: [SR-14.2.2-3, 2014-SR-14.2.2-3, 2002-SR-14.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: function-with-sections-returning-control
*> source-format: free
*>---
*> §2023:14.2.2 SR3 (§2014:14.2.2 and §2002:14.1.2 likewise): "The
*> RETURNING phrase shall be specified in a function definition and in
*> a function prototype definition." The rule is of FORMATS 1 AND 2,
*> and a section follows the header of the function definition PDSECF
*> (format 1). The definition is one line, so the mark covers the whole
*> of it. Fails if the header is checked without sections alone.
IDENTIFICATION DIVISION.
FUNCTION-ID. PDSECF. DATA DIVISION. LINKAGE SECTION. 01 R PIC 9. PROCEDURE DIVISION. S1 SECTION. P1. GOBACK. END FUNCTION PDSECF. *> <<
IDENTIFICATION DIVISION.
PROGRAM-ID. PDSECG.
PROCEDURE DIVISION.
    DISPLAY "FUNCTION WITH A SECTION"
    STOP RUN.
END PROGRAM PDSECG.
