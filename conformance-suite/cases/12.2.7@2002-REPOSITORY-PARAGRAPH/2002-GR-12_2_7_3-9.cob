*>--- conformance-case
*> id: 2002-GR-12_2_7_3-9
*> rules: [2002-GR-12.2.7.3-9, 2014-GR-12.3.7.3-9, GR-12.3.8.4-9]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.7.3 GR9: "The compiler shall use the information specified for interface-name-2 together with the external
*> repository to determine the details of the interface that is to be used". The program invokes a method through an
*> object reference described with an interface that its REPOSITORY paragraph names. The method and its RETURNING item
*> are details of that interface, and the interface definition is in the same compilation group.
*> A compiler that does not take the details of the interface refuses the INVOKE statement, or does not return HELLO.
*> The later texts have the same rule: §2014:12.3.7.3 GR9, §2023:12.3.8.4 GR9.
IDENTIFICATION DIVISION.
INTERFACE-ID. IGREET.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. GREET.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(5).
PROCEDURE DIVISION RETURNING R.
END METHOD GREET.
END INTERFACE IGREET.
IDENTIFICATION DIVISION.
CLASS-ID. CGREET INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE IGREET
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS IGREET.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. GREET.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(5).
PROCEDURE DIVISION RETURNING R.
    MOVE "HELLO" TO R
    GOBACK.
END METHOD GREET.
END OBJECT.
END CLASS CGREET.
IDENTIFICATION DIVISION.
PROGRAM-ID. MAINI.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE IGREET
    CLASS CGREET.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C USAGE OBJECT REFERENCE CGREET.
01 O USAGE OBJECT REFERENCE IGREET.
01 T PIC X(5) VALUE SPACES.
PROCEDURE DIVISION.
    INVOKE CGREET "NEW" RETURNING C
    SET O TO C
    INVOKE O "GREET" RETURNING T
    DISPLAY "GOT " T
    STOP RUN.
END PROGRAM MAINI.
