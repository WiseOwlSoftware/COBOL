*>--- conformance-case
*> id: use_object_class_before_interface
*> rules: [2002-GR-14.8.45.3-13, 2014-GR-14.9.45.3-13, GR-14.9.49.4-14]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2002:14.8.45.3 GR13 (§2014:14.9.45.3 GR13, §2023:14.9.49.4 GR14): the USE statements are analyzed in the
*> order in which they are specified, first "a) If class-name-1 is specified and the exception object that was
*> raised is a factory object or instance object of class-name-1 or of a subclass of class-name-1, the associated
*> declarative is executed and no other declaratives are executed; otherwise, all of the USE statements in the
*> source element are analyzed again and: b) If interface-name-1 is specified and the exception object that was
*> raised is described with an IMPLEMENTS clause that references interface-name-1, the associated declarative is
*> executed".
*> The declarative for the interface UCIIF is written first. An object of UCICLS, which implements it, selects
*> the declarative of the class all the same, and so does the factory object of its subclass UCISUB. An object of
*> UCIOTH, which implements the interface and has no declarative of its own, selects the declarative of the
*> interface.
*> A compiler that takes the first match in the source displays INTERFACE for the first object.
*> An object of UCINON, of no class that a USE statement names and without an IMPLEMENTS clause, satisfies neither a) nor
*> b): no declarative is executed and the next statement is. A compiler that gives the statement with the interface
*> every object that no class took displays INTERFACE for it.
*> The factory object of UCIFAC, whose FACTORY paragraph has the IMPLEMENTS clause and whose instances implement
*> nothing, selects the declarative of the interface: it is described with the clause. A compiler that looks at the
*> OBJECT paragraph alone executes no declarative for it.
>>TURN EC-OO-EXCEPTION CHECKING ON
IDENTIFICATION DIVISION.
INTERFACE-ID. UCIIF.
END INTERFACE UCIIF.
IDENTIFICATION DIVISION.
CLASS-ID. UCICLS INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE UCIIF.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS UCIIF.
END OBJECT.
END CLASS UCICLS.
IDENTIFICATION DIVISION.
CLASS-ID. UCISUB INHERITS FROM UCICLS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS UCICLS.
END CLASS UCISUB.
IDENTIFICATION DIVISION.
CLASS-ID. UCIOTH INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE UCIIF.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS UCIIF.
END OBJECT.
END CLASS UCIOTH.
IDENTIFICATION DIVISION.
CLASS-ID. UCINON INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS UCINON.
IDENTIFICATION DIVISION.
CLASS-ID. UCIFAC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE UCIIF.
IDENTIFICATION DIVISION.
FACTORY. IMPLEMENTS UCIIF.
END FACTORY.
END CLASS UCIFAC.
IDENTIFICATION DIVISION.
PROGRAM-ID. UCIMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS UCICLS
    CLASS UCISUB
    CLASS UCIOTH
    CLASS UCINON
    CLASS UCIFAC
    INTERFACE UCIIF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION OBJECT UCIIF.
D1-P.
    DISPLAY "  INTERFACE"
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER EXCEPTION OBJECT UCICLS.
D2-P.
    DISPLAY "  CLASS"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
M-P.
    DISPLAY "OBJECT OF THE CLASS"
    INVOKE UCICLS "NEW" RETURNING O
    RAISE O
    DISPLAY "FACTORY OF THE SUBCLASS"
    SET O TO UCISUB
    RAISE O
    DISPLAY "OBJECT OF THE OTHER CLASS"
    INVOKE UCIOTH "NEW" RETURNING O
    RAISE O
    DISPLAY "OBJECT WITHOUT THE INTERFACE"
    INVOKE UCINON "NEW" RETURNING O
    RAISE O
    DISPLAY "FACTORY WITH THE INTERFACE"
    SET O TO UCIFAC
    RAISE O
    DISPLAY "END"
    STOP RUN.
END PROGRAM UCIMAIN.
