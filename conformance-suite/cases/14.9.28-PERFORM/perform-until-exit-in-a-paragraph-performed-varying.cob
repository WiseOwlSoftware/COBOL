*>--- conformance-case
*> id: perform-until-exit-in-a-paragraph-performed-varying
*> rules: [SR-14.9.28.3-8]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: perform-until-exit-in-a-paragraph-performed-varying-control
*> source-format: free
*>---
*> §2023:14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be specified in a PERFORM statement with or under a PERFORM
*> statement with the VARYING phrase". The rule stands under FORMATS 1 AND 2: here the PERFORM statement with the VARYING
*> phrase is an out-of-line one, and the marked statement stands in the paragraph P1 that it performs, so in its range
*> (§2023:14.9.28.4 GR1: "The range includes all statements that are executed as the result of a transfer of control in the
*> range of the PERFORM statement").
*> Fails if only the inline PERFORM statements that contain the marked one are examined.
IDENTIFICATION DIVISION.
PROGRAM-ID. PFUXPV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 2
    DISPLAY "DONE"
    STOP RUN.
P1.
    PERFORM UNTIL EXIT *> <<
        DISPLAY "P"
        EXIT PERFORM
    END-PERFORM.
