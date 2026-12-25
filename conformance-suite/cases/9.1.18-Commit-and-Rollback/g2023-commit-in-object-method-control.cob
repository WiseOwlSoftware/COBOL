*>--- conformance-case
*> id: g2023-commit-in-object-method-control
*> rules: [SR-9.1.18.6-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of g2023-commit-in-object-method:
*> the same program without the violation.
IDENTIFICATION DIVISION.
CLASS-ID. APCSTCBK.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. DOWORK.
PROCEDURE DIVISION.
    CONTINUE.
END METHOD DOWORK.
END OBJECT.
END CLASS APCSTCBK.
IDENTIFICATION DIVISION.
PROGRAM-ID. APCSTCMBK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM APCSTCMBK.
