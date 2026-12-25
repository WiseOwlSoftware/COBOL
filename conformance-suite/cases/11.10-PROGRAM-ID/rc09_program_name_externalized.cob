*>--- conformance-case
*> id: rc09_program_name_externalized
*> rules: [FMT-11.10.2, 2002-FMT-11.9.1, 2014-FMT-11.10.1,
*>    GR-11.10.4-1, 2002-GR-11.9.3-1, 2014-GR-11.10.3-1,
*>    GR-11.10.4-6, 2014-GR-11.10.3-6, 2002-GR-11.9.3-6,
*>    2002-FMT-12.2.7.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:11.10.2 (§2002:11.9.1; §2014:11.10.1): AS literal-1 in a program definition,
*> alone and before an attribute, and in a program prototype. §2023:11.10.4 GR1 and GR6
*> (§2002:11.9.3; §2014:11.10.3): the literal is the name externalized to the operating
*> environment, so the CALL through the prototype and the CALL of the literal reach
*> RC09PNX, and no program answers to that declared name.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC09PNP AS "rc09-ext" PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(3).
PROCEDURE DIVISION USING A.
END PROGRAM RC09PNP.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC09PN AS "RC09PNO" IS INITIAL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. PROGRAM RC09PNP AS "rc09-ext".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC X(3) VALUE "abc".
PROCEDURE DIVISION.
    CALL RC09PNP USING B.
    CALL "rc09-ext" USING B.
    CALL "RC09PNX" USING B ON EXCEPTION DISPLAY "NOT EXTERNAL" END-CALL.
    STOP RUN.
END PROGRAM RC09PN.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC09PNX AS "rc09-ext".
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(3).
PROCEDURE DIVISION USING A.
    DISPLAY "CALLED " A.
END PROGRAM RC09PNX.
