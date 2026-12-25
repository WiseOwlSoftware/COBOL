*>--- conformance-case
*> id: g2023-commit-in-object-method
*> rules: [SR-9.1.18.6-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-commit-in-object-method-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:9.1.18.6 p1 - "APPLY COMMIT clauses, and the COMMIT and ROLLBACK statements are not
*> permitted in factory and object classes, nor in any of their methods": a method of an instance
*> definition has a COMMIT statement. Another rule forbids it too (§2023:14.9.7.3 SR1), so no
*> program breaks this part alone.
IDENTIFICATION DIVISION.
CLASS-ID. APCSTCB.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. DOWORK.
PROCEDURE DIVISION.
    COMMIT. *> <<
END METHOD DOWORK.
END OBJECT.
END CLASS APCSTCB.
IDENTIFICATION DIVISION.
PROGRAM-ID. APCSTCMB.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM APCSTCMB.
