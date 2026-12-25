*>--- conformance-case
*> id: call_restricted_pointer_converts_to_its_prototype
*> rules: [2002-GR-14.8.4.3-7]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:14.8.4.3 GR7: "If the NESTED phrase is not specified, program-prototype-name-1, or the program prototype
*> specified in the definition of identifier-1 if it is defined as a restricted program-pointer, is used to
*> determine the characteristics of the called program."
*> PP is restricted to the prototype CRPS, whose formal parameter is PIC X(4). The argument passed by content is
*> a PIC X(2) item with "AB": it is moved to an item described as the formal parameter, and arrives with two
*> spaces. The second CALL names the prototype.
*> A compiler that takes the characteristics from the argument passes two characters, and what follows them is
*> not defined.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRPS IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(4).
PROCEDURE DIVISION USING L.
END PROGRAM CRPS.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRPM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM CRPS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TP TYPEDEF USAGE PROGRAM-POINTER TO CRPS.
01 PP TYPE TP.
01 W PIC X(2) VALUE "AB".
PROCEDURE DIVISION.
M-P.
    SET PP TO ADDRESS OF PROGRAM CRPS
    CALL PP USING BY CONTENT W
    CALL CRPS USING BY CONTENT "CD"
    STOP RUN.
END PROGRAM CRPM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRPS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(4).
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "[" L "]"
    GOBACK.
END PROGRAM CRPS.
