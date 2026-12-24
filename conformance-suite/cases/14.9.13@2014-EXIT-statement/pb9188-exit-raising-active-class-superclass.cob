*>--- conformance-case
*> id: pb9188-exit-raising-active-class-superclass
*> rules: [2014-SR-14.9.13.2-5]
*> source-format: free
*> portable: unverified
*>---
*> §2014:14.9.13.2 SR5c: for ACTIVE-CLASS "the class of the object containing this EXIT statement and the presence or
*> absence of the FACTORY phrase is the same in the data description entry of identifier-1 as in the RAISING phrase of the
*> procedure division header". The class of X is P9188A and the header names BASE, its superclass: not the same class.
*> SR5a, for an object-class-name, says "or one of the superclasses of that class"; c) does not. COBOL-2002 and COBOL-2023,
*> and the GOBACK statement of COBOL-2014, admit the superclass: pb9188_exit_raising_active_class_superclass.
>>TURN EC-OO-EXCEPTION CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. P9188A INHERITS FROM BASE.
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
PROCEDURE DIVISION RAISING BASE.
P1.
    SET X TO SELF.
    EXIT METHOD RAISING X.
END METHOD M1.
END OBJECT.
END CLASS P9188A.
