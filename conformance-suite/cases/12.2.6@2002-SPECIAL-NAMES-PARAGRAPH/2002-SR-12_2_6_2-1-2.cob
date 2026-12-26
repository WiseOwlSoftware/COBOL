*>--- conformance-case
*> id: 2002-SR-12_2_6_2-1-2
*> rules: [2002-SR-12.2.6.2-1, 2014-SR-12.3.6.2-1, SR-12.3.7.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: cursor-and-crt-status-at-the-outer-level-of-a-class-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:12.2.6.2 SR1: "At the outer level of a source unit that defines a class, the CURSOR and CRT STATUS clauses
*> shall not be specified." A refusal: the CRT STATUS clause stands at the outer level of a class. The factory definition
*> has the same clause for the same item, which SR2 allows, and the control has it there alone. No data item can be
*> declared at the outer level of a class, so the clause cannot name one that is visible there: that is the same
*> violation. A compiler that accepts the clause fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR1, §2023:12.3.7.3 SR1.
IDENTIFICATION DIVISION.
CLASS-ID. SOLCLS INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST. *> <<
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CRT-ST  PIC X(4).
PROCEDURE DIVISION.
END FACTORY.
IDENTIFICATION DIVISION.
OBJECT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(6) VALUE 1001.
PROCEDURE DIVISION.
METHOD-ID. HELLO.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "HELLO".
END METHOD HELLO.
END OBJECT.
END CLASS SOLCLS.
IDENTIFICATION DIVISION.
PROGRAM-ID. SOLPRG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS SOLCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  O USAGE OBJECT REFERENCE SOLCLS.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE SOLCLS "NEW" RETURNING O
    INVOKE O "HELLO"
    STOP RUN.
END PROGRAM SOLPRG.
