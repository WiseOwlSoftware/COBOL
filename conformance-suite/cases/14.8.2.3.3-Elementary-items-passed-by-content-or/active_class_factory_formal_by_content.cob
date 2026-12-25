*>--- conformance-case
*> id: active_class_factory_formal_by_content
*> rules: [GR-14.8.2.3.3-1, 2014-SR-14.8.1.2.2-1, 2002-SR-14.7.1.2.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.8.2.3.3 1) (§2014:14.8.1.2.2, §2002:14.7.1.2.2): the method is invoked with SELF, and "a SET statement shall be
*> valid in the activating unit with the argument as the sending operand and an object reference described with the
*> ACTIVE-CLASS phrase, where the presence or absence of the FACTORY phrase is the same as in the formal parameter, as the
*> receiving operand." The formal parameter is described with FACTORY OF ACTIVE-CLASS.
*> The argument is described with FACTORY OF ACTIVE-CLASS too, and conforms. Fails if a compiler takes the receiving operand
*> always without FACTORY.
IDENTIFICATION DIVISION.
CLASS-ID. ACFC1C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION USING P.
    DISPLAY "M".
END METHOD M.
METHOD-ID. N.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
01 AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION.
    INVOKE SELF "M" USING BY CONTENT AF
    DISPLAY "N".
END METHOD N.
END OBJECT.
END CLASS ACFC1C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACFC1M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ACFC1C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R USAGE OBJECT REFERENCE ACFC1C.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE ACFC1C "NEW" RETURNING R
    INVOKE R "N"
    STOP RUN.
END PROGRAM ACFC1M.
