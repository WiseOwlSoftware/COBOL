*>--- conformance-case
*> id: pb7996_all_literal_argument_user_function
*> rules: [SR-8.4.3.2.3-2, SR-8.4.3.2.3-8, 2002-SR-8.4.2.2.2-2, 2002-SR-8.4.2.2.2-6,
*>    2014-SR-8.4.2.2.2-2, 2014-SR-8.4.2.2.2-8]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> The user-defined function twin of pb7996_all_literal_argument_without_function. §2023:8.4.3.2.3 SR8 admits a literal as argument-1 and
*> §2023:8.3.3.6.3 SR1 a figurative constant wherever it admits a literal; SR2 lets the word FUNCTION be omitted. Each literal
*> has the length its ALL phrase writes (§2023:8.3.3.6.4 GR3), so ALL "ab" is "ab" and ALL SPACES one space.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB7996UF.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X ANY LENGTH.
01 Q PIC 99.
PROCEDURE DIVISION USING P RETURNING Q.
    MOVE FUNCTION LENGTH(P) TO Q
    IF P = "ab" DISPLAY "is ab" END-IF
    GOBACK.
END FUNCTION PB7996UF.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7996UM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION PB7996UF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 99.
PROCEDURE DIVISION.
    MOVE PB7996UF (ALL "ab") TO N DISPLAY N
    MOVE FUNCTION PB7996UF (ALL "ab") TO N DISPLAY N
    MOVE PB7996UF (ALL SPACES) TO N DISPLAY N
    STOP RUN.
END PROGRAM PB7996UM.
