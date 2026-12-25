*>--- conformance-case
*> id: g2023-apply-commit-in-interface-control
*> rules: [SR-12.4.6.3.3-6]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of g2023-apply-commit-in-interface:
*> the same program without the violation.
IDENTIFICATION DIVISION.
INTERFACE-ID. APCIFDBK.
ENVIRONMENT DIVISION.
END INTERFACE APCIFDBK.
IDENTIFICATION DIVISION.
PROGRAM-ID. APCIFMBK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM APCIFMBK.
