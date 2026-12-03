*>--- conformance-case
*> id: pb6717-invoke-returning-cites-2002
*> rules: [GR-14.8.3.3-1]
*> source-format: free
*> portable: unverified
*>---
*> ISO/IEC 1989:2002 14.7.2.2 (the returning-items clause COBOL-2023 numbers §2023:14.8.3.3) rule 1: an object-reference
*> returning item not described ACTIVE-CLASS conforms "the same as if a SET statement were performed in the activated
*> runtime element with the returning item in the activated element as the sending operand". The standard class BASE's
*> New returns an object of the class it is invoked on (N6717A), and §2002:14.8.35.2 SR12 a) admits into a receiver
*> described with a class-name (N6717B) only a sender of that class or a subclass of it: N6717A is neither, so the INVOKE
*> RETURNING does not conform (§2002:14.8.22.3 GR8 places the result into identifier-4). The refusal can fail two ways:
*> not refused at all, or refused citing another edition's clause in place of §2002:14.7.2.2 (kb/Work PB6717, the
*> COBOL-2002 number of the rule; the 2014 twin is pb6717-invoke-returning-cites-2014).
IDENTIFICATION DIVISION.
CLASS-ID. N6717A INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
END OBJECT.
END CLASS N6717A.

IDENTIFICATION DIVISION.
CLASS-ID. N6717B INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
END OBJECT.
END CLASS N6717B.

IDENTIFICATION DIVISION.
PROGRAM-ID. N6717MAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS N6717A
    CLASS N6717B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OB USAGE OBJECT REFERENCE N6717B.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE N6717A "New" RETURNING OB.
    STOP RUN.
END PROGRAM N6717MAIN.
