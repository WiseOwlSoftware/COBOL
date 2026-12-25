*>--- conformance-case
*> id: g2023-rollback-in-factory-method
*> rules: [SR-9.1.18.6-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-commit-in-factory-method-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:9.1.18.6 p1 - "APPLY COMMIT clauses, and the COMMIT and ROLLBACK statements are not
*> permitted in factory and object classes, nor in any of their methods": a method of a factory
*> definition has a ROLLBACK statement. Another rule forbids it too (§2023:14.9.36.3 SR1), so no
*> program breaks this part alone.
*> Fails if the statement is refused in the methods of the instance definition only.
IDENTIFICATION DIVISION.
CLASS-ID. APCFARC.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. DOWORK.
PROCEDURE DIVISION.
    ROLLBACK. *> <<
END METHOD DOWORK.
END FACTORY.
END CLASS APCFARC.
IDENTIFICATION DIVISION.
PROGRAM-ID. APCFARM.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM APCFARM.
