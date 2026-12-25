*>--- conformance-case
*> id: pb9184-set-to-qualified-super
*> rules: [SR-14.9.39.3-9, 2002-SR-14.8.35.2-9, SR-8.4.3.8.3-3,
*>    2002-SR-8.4.2.8.2-3, 2014-SR-8.4.2.8.2-3]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb9184-set-to-qualified-super-control
*>---
*> §2023:14.9.39.3 SR9 (§2014:14.9.35.2 SR9, §2002:14.8.35.2 SR9): "the predefined object reference SUPER shall not be
*> specified". The predefined object reference is written with or without the class-name that qualifies it (§2023:8.4.3.8.2),
*> and §2023:8.4.3.8.3 SR3 lets SUPER stand only where a method or a property is selected. Read as the class-name P9184A
*> alone, the sender would be the factory object of P9184A.
IDENTIFICATION DIVISION.
CLASS-ID. P9184A.
OBJECT.
PROCEDURE DIVISION.
END OBJECT.
END CLASS P9184A.
IDENTIFICATION DIVISION.
CLASS-ID. P9184B INHERITS FROM P9184A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P9184A.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. GO-UP.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
MAIN.
    SET O TO P9184A OF SUPER  *> <<
    CONTINUE.
END METHOD GO-UP.
END OBJECT.
END CLASS P9184B.
