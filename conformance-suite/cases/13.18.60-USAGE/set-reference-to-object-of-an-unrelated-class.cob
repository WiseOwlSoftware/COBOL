*>--- conformance-case
*> id: set-reference-to-object-of-an-unrelated-class
*> rules: [GR-13.18.60.4-22, 2014-GR-13.18.60.3-21,
*>    2002-GR-13.16.58.3-14, SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
*>    2002-SR-14.8.35.2-12]
*> flag: {kind: syntax, at: {from: 2002}, why: "the SET statement uses
*>    two references whose classes the source text gives"}
*> control: set-reference-to-object-of-an-unrelated-class-control
*> source-format: free
*>---
*> §2023:13.18.60.4 GR22 (§2014:13.18.60.3 GR21, §2002:13.16.58.3 GR14): an object reference described with a
*> class-name refers to an object of that class or of a subclass of it. UNRB is no subclass of UNRA, so the SET
*> statement of the marked line is refused.
IDENTIFICATION DIVISION.
CLASS-ID. UNRA INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS UNRA.
IDENTIFICATION DIVISION.
CLASS-ID. UNRB INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS UNRB.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNRM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS UNRA
    CLASS UNRB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A USAGE OBJECT REFERENCE UNRA.
01 B USAGE OBJECT REFERENCE UNRB.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE UNRB "New" RETURNING B
    SET A TO B *> <<
    STOP RUN.
END PROGRAM UNRM.
