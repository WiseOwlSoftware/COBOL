*>--- conformance-case
*> id: strong14-pd-returning-legal
*> rules: [SR-14.2.2-3, 2014-SR-14.2.2-3, 2002-SR-14.1.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.2.2 SR3: "The RETURNING phrase shall be specified in
*> a function definition and in a function prototype definition."
*> (§2014:14.2.2 SR3 and §2002:14.1.2 SR3 likewise.) A function
*> prototype definition and a function definition each specify
*> RETURNING. Each is written on one line, so a flagged test
*> marks the whole definition. The control of the flagged tests.
*> Fails if either definition is refused.
IDENTIFICATION DIVISION.
FUNCTION-ID. S14RTP IS PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 R PIC 9. PROCEDURE DIVISION RETURNING R. END FUNCTION S14RTP.
IDENTIFICATION DIVISION.
FUNCTION-ID. S14RTF. DATA DIVISION. LINKAGE SECTION. 01 R PIC 9. PROCEDURE DIVISION RETURNING R. END FUNCTION S14RTF.
IDENTIFICATION DIVISION.
PROGRAM-ID. S14RTM.
PROCEDURE DIVISION.
    DISPLAY "RETURNING PHRASE"
    GOBACK.
END PROGRAM S14RTM.
