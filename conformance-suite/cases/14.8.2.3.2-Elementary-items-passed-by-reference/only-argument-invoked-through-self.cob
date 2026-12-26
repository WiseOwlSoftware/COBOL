*>--- conformance-case
*> id: only-argument-invoked-through-self
*> rules: [GR-14.8.2.3.2-4]
*> flag: {kind: syntax, at: {from: 2023}, why: "The argument and the formal parameter are both described in the compilation group."}
*> control: only-argument-invoked-through-self-control
*> source-format: free
*>---
*> §2023:14.8.2.3.2 rule 4: "If the formal parameter is described with the ACTIVE-CLASS phrase, one of the following
*> conditions shall be true:" a) the argument is "an object reference described with the ACTIVE-CLASS phrase" and the method
*> is "invoked with the predefined object references SELF or SUPER, or with an object reference described with the
*> ACTIVE-CLASS phrase"; b) the argument is "an object reference described with an object-class-name and the ONLY phrase"
*> and the method is "invoked with that object-class-name or with an object reference described with that object-class-name
*> and the ONLY phrase".
*> The formal parameter of M is described with ACTIVE-CLASS. YO, the argument of the marked line, is described with ONLYSELF
*> and ONLY, which condition b) asks for, and M is invoked with SELF, which condition a) asks for. Neither condition is true
*> as a whole: the object of SELF may be one of a subclass of ONLYSELF.
*> A compiler that checks the argument and the invocation separately accepts the line.
IDENTIFICATION DIVISION.
PROGRAM-ID. ONLYSELM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ONLYSELF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R USAGE OBJECT REFERENCE ONLYSELF ONLY.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE ONLYSELF "NEW" RETURNING R
    INVOKE R "N"
    STOP RUN.
END PROGRAM ONLYSELM.
IDENTIFICATION DIVISION.
CLASS-ID. ONLYSELF INHERITS FROM BASE.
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
01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION USING P.
    DISPLAY "M".
END METHOD M.
METHOD-ID. N.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 YA USAGE OBJECT REFERENCE ACTIVE-CLASS.
01 YO USAGE OBJECT REFERENCE ONLYSELF ONLY.
PROCEDURE DIVISION.
    INVOKE SELF "M" USING YO *> <<
    DISPLAY "N".
END METHOD N.
END OBJECT.
END CLASS ONLYSELF.
