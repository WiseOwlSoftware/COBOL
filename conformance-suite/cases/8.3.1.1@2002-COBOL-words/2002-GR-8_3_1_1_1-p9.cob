*>--- conformance-case
*> id: 2002-GR-8_3_1_1_1-p9
*> rules: [2002-GR-8.3.1.1.1-p9, 2014-GR-8.3.1.1.1-p9, GR-8.3.2.2-p9]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.3.1.1.1 p9: "For any externalized user-defined words for which the AS phrase is not specified, the
*> implementor defines the mapping between the user-defined word and the corresponding name that is externalized to the
*> operating environment." The name itself is the implementor's, and the call finds the program under it, because the
*> mapping of the literal is the same one. §2002:7.2.8.2 GR2a: "When COBOL is specified, that program-name or
*> method-name is treated as a COBOL word that maps to the externalized name of the method to be invoked or the program
*> to be called, canceled, or referenced in the program-address-identifier, respectively, applying the same implementor
*> defined mapping rules as for a method-name or program-name for which no AS phrase is specified", and COBOL is the
*> default (§2002:7.2.8.2 GR1). In a COBOL word a lower case letter is the same as the upper case one, so the three
*> literals are one word and call the separately defined program Extword three times.
*> A compiler that externalizes the name in the case it is written in, and takes the literal as it stands, does not find
*> the program for EXTWORD. One that takes the three literals as three programs does not count to 3.
*> The later texts have the same rule: §2014:8.3.1.1.1 p9, §2023:8.3.2.2 p9.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTWORDM.
PROCEDURE DIVISION.
MAIN-P.
    CALL "EXTWORD"
    CALL "extword"
    CALL "ExtWord"
    STOP RUN.
END PROGRAM EXTWORDM.
IDENTIFICATION DIVISION.
PROGRAM-ID. Extword.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
01 NE PIC Z.
PROCEDURE DIVISION.
MAIN-P.
    ADD 1 TO N
    MOVE N TO NE
    DISPLAY "CALL " NE
    GOBACK.
END PROGRAM Extword.
