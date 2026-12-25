*>--- conformance-case
*> id: exception_name_file_sharing_in_every_statement
*> rules: [2014-DOC-A.4.6-7]
*> accept: [2014]
*> requires: [A.4.7, A.4.12]
*> source-format: free
*>---
*> §2014:A.4.6 item 7: EC-I-O-FILE-SHARING in the statements that name an
*> exception condition. The name stands in the TURN directive, the USE
*> statement, the RAISE statement, and the RAISING phrase of EXIT PROGRAM and
*> of GOBACK. (The RAISING phrase of the procedure division header takes only a
*> name of EC-USER, §2014:14.2.2 SR7.) The condition is raised in the main
*> program, then by each called program in its caller, and the declarative
*> shows its name each time. A compiler that has no such exception name refuses
*> the program; one that does not pass the condition to the caller shows no USE
*> line after IN EXIT or IN GOBACK.
>>TURN EC-I-O-FILE-SHARING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ECFSEVY.
PROCEDURE DIVISION.
DECLARATIVES.
D-1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-FILE-SHARING.
D-P.
    DISPLAY "USE " FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    RAISE EXCEPTION EC-I-O-FILE-SHARING
    CALL "ECFSEVYX1"
    CALL "ECFSEVYG1"
    DISPLAY "END"
    STOP RUN.
END PROGRAM ECFSEVY.
IDENTIFICATION DIVISION.
PROGRAM-ID. ECFSEVYX1.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "IN EXIT"
    EXIT PROGRAM RAISING EXCEPTION EC-I-O-FILE-SHARING.
END PROGRAM ECFSEVYX1.
IDENTIFICATION DIVISION.
PROGRAM-ID. ECFSEVYG1.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "IN GOBACK"
    GOBACK RAISING EXCEPTION EC-I-O-FILE-SHARING.
END PROGRAM ECFSEVYG1.
