*>--- conformance-case
*> id: pb9187-exit-raising-active-class-factory
*> rules: [2014-SR-14.9.13.2-5]
*> source-format: free
*> portable: unverified
*>---
*> §2014:14.9.13.2 SR5c: for ACTIVE-CLASS "the presence or absence of the FACTORY phrase is the same in the data description
*> entry of identifier-1 as in the RAISING phrase of the procedure division header". X has no FACTORY phrase and the header
*> has one. The GOBACK statement of the same edition has no such condition: pb9187_goback_raising_active_class_factory.
>>TURN EC-OO-EXCEPTION CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. P9187B INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION RAISING FACTORY OF P9187B.
P1.
    SET X TO SELF.
    EXIT METHOD RAISING X.
END METHOD M1.
END OBJECT.
END CLASS P9187B.
