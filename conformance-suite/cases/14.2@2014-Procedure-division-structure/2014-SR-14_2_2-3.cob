*>--- conformance-case
*> id: 2014-SR-14_2_2-3
*> rules: [2014-SR-14.2.2-3, SR-14.2.2-3, 2002-SR-14.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: strong14-pd-returning-legal
*> source-format: free
*>---
*> §2023:14.2.2 SR3: "The RETURNING phrase shall be specified in
*> a function definition and in a function prototype definition."
*> (§2014:14.2.2 and §2002:14.1.2 likewise.) The function
*> prototype definition S14RTP has no RETURNING phrase. Fails if
*> the marked line is accepted in silence.
IDENTIFICATION DIVISION.
FUNCTION-ID. S14RTP IS PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 R PIC 9. PROCEDURE DIVISION. END FUNCTION S14RTP. *> <<
IDENTIFICATION DIVISION.
FUNCTION-ID. S14RTF. DATA DIVISION. LINKAGE SECTION. 01 R PIC 9. PROCEDURE DIVISION RETURNING R. END FUNCTION S14RTF.
IDENTIFICATION DIVISION.
PROGRAM-ID. S14RTM.
PROCEDURE DIVISION.
    DISPLAY "RETURNING PHRASE"
    GOBACK.
END PROGRAM S14RTM.
