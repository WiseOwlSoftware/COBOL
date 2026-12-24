*>--- conformance-case
*> id: 2002-SR-12_2_6_2-1-2
*> rules: [2002-SR-12.2.6.2-1, 2014-SR-12.3.6.2-1, SR-12.3.7.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR1: "At the outer level of a source unit that defines a class, the CURSOR and CRT STATUS clauses
*> shall not be specified." A refusal: the CRT STATUS clause stands at the outer level of a class. The instance
*> definition holds an item of the name, which is not visible there. A compiler that accepts the clause fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR1, §2023:12.3.7.3 SR1.
IDENTIFICATION DIVISION.
CLASS-ID. CLSCRT INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(6).
01  CRT-ST  PIC X(4).
PROCEDURE DIVISION.
END OBJECT.
END CLASS CLSCRT.
