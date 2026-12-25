*>--- conformance-case
*> id: g2023-apply-commit-in-interface
*> rules: [SR-12.4.6.3.3-6]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-in-interface-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR6 - "This clause shall not be specified in a class, factory, or interface
*> definition": an interface definition has it. Another rule forbids it too (§2023:12.4.3 SR1: an
*> interface definition has no input-output section, nor an item or a file that the clause could
*> name), so no program breaks this part alone. The section header stands on the line of the clause,
*> because a compiler may report either.
IDENTIFICATION DIVISION.
INTERFACE-ID. APCIFDB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION. I-O-CONTROL. APPLY COMMIT ON APCITEM. *> <<
END INTERFACE APCIFDB.
IDENTIFICATION DIVISION.
PROGRAM-ID. APCIFMB.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM APCIFMB.
