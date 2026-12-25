*>--- conformance-case
*> id: g2023-commit-in-factory-method-control
*> rules: [SR-9.1.18.6-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of g2023-commit-in-factory-method and g2023-rollback-in-factory-method:
*> the same program without the violation.
IDENTIFICATION DIVISION.
CLASS-ID. APCFAKC.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. DOWORK.
PROCEDURE DIVISION.
    CONTINUE.
END METHOD DOWORK.
END FACTORY.
END CLASS APCFAKC.
IDENTIFICATION DIVISION.
PROGRAM-ID. APCFAKM.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM APCFAKM.
