*>--- conformance-case
*> id: pb8213-property-in-chained
*> rules: [FMT-8.4.3.9.2, 2002-FMT-8.4.2.9.1, 2014-FMT-8.4.2.9.1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8213. The object property prints one word between the property-name and its object: "property-name-1 OF" class-name-1
*> or identifier-1 (§2002:8.4.2.9.1, §2014:8.4.2.9.1, §2023:8.4.3.9.2). "The words IN and OF are equivalent." is a rule of
*> qualification (§2002:8.4.1.1.2 SR3, §2014:8.4.1.1.2 SR3, §2023:8.4.2.2.3 SR3), and a property is no qualified name.
*> The object of the first property is a property itself, and only that inner one is written with IN. Why it can fail: the
*> reference is parsed as a qualified name, where both words are read, and the property is resolved from it.
IDENTIFICATION DIVISION.
CLASS-ID. P8213C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F-PROP PIC X(4) VALUE "fact" PROPERTY.
PROCEDURE DIVISION.
END FACTORY.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O-PROP PIC X(4) VALUE "prop" PROPERTY.
01 NEXT-O USAGE OBJECT REFERENCE P8213C PROPERTY.
PROCEDURE DIVISION.
END OBJECT.
END CLASS P8213C.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8213.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P8213C
    PROPERTY F-PROP PROPERTY O-PROP PROPERTY NEXT-O.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GT TYPEDEF STRONG.
   05 OG USAGE OBJECT REFERENCE P8213C.
01 G  TYPE GT.
01 G2 TYPE GT.
01 O USAGE OBJECT REFERENCE P8213C.
01 U USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE P8213C "NEW" RETURNING O.
    SET OG IN G TO O.
    SET NEXT-O OF O TO O.
    DISPLAY O-PROP OF NEXT-O IN O.
    STOP RUN.
END PROGRAM P8213.
