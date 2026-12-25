*>--- conformance-case
*> id: function-with-sections-returning-control
*> rules: [SR-14.2.2-3, 2014-SR-14.2.2-3, 2002-SR-14.1.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.2.2 SR3 (§2014:14.2.2 and §2002:14.1.2 likewise). The
*> control of function-with-sections-without-returning: the function
*> definition, whose header is followed by a section, specifies the
*> RETURNING phrase.
IDENTIFICATION DIVISION.
FUNCTION-ID. PDSECF. DATA DIVISION. LINKAGE SECTION. 01 R PIC 9. PROCEDURE DIVISION RETURNING R. S1 SECTION. P1. GOBACK. END FUNCTION PDSECF.
IDENTIFICATION DIVISION.
PROGRAM-ID. PDSECG.
PROCEDURE DIVISION.
    DISPLAY "FUNCTION WITH A SECTION"
    STOP RUN.
END PROGRAM PDSECG.
