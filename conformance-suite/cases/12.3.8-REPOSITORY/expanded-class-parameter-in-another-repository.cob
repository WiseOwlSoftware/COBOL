*>--- conformance-case
*> id: expanded-class-parameter-in-another-repository
*> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: expanded-class-parameter-in-another-repository-control
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:12.3.8.3 SR4 (§2014:12.3.7.2 SR4 and §2002:12.2.7.2 SR4 the same, of class-names): "Object-class-name-2,
*> object-class-name-3, and interface-name-1 shall be defined in the same REPOSITORY paragraph where object-class-name-1 is defined."
*> The actual parameter of the marked specifier has a class specifier in the REPOSITORY paragraph of the first program
*> only. Fails if the names of all REPOSITORY paragraphs of the compilation group are kept in one table.
IDENTIFICATION DIVISION.
CLASS-ID. XCORI.
END CLASS XCORI.
IDENTIFICATION DIVISION.
CLASS-ID. XCORB USING T.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS T.
END CLASS XCORB.
IDENTIFICATION DIVISION.
PROGRAM-ID. XCOR1.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XCORI.
PROCEDURE DIVISION.
MAIN-P.
    CALL "XCOR2"
    STOP RUN.
END PROGRAM XCOR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. XCOR2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XCORB
    CLASS REX EXPANDS XCORB USING XCORI. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    GOBACK.
END PROGRAM XCOR2.
