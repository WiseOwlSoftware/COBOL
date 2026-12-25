*>--- conformance-case
*> id: apply-commit-group-with-object-reference
*> rules: [SR-12.4.6.3.3-7, SR-9.1.18.6-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: apply-commit-group-with-object-reference-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR7: "APPLY COMMIT clauses shall not include data items containing object-reference data items."
*> The strongly typed group WS-GRP contains the object reference WT-O and is named in the clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACGOR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON WS-CNT WS-GRP. *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WT IS TYPEDEF STRONG.
   05 WT-N PIC 9(4).
   05 WT-O USAGE OBJECT REFERENCE.
01 WS-CNT PIC 9(4) VALUE 0.
01 WS-GRP TYPE WT.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM ACGOR.
