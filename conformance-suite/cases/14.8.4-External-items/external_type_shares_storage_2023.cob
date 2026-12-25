*>--- conformance-case
*> id: external_type_shares_storage_2023
*> rules: [GR-14.8.4.3-p2, GR-13.18.22.4-3, GR-13.18.33.4-1,
*>    SR-13.18.22.3-1, SR-13.18.22.3-5]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.8.4.3: "For external type declarations and their use, the rules specified in 8.5.3, Types and 13.18.57, TYPE clause
*> apply." §2023:13.18.22.4 GR3: "If a type declaration is specified with the EXTERNAL phrase, the record descriptions in which it
*> is specified are also external and subject to the same rules."
*> Two programs declare the external type T-EXT alike, and a record REC-1 of it that has no EXTERNAL clause. The record is
*> external, so the called program has the content of the caller, and the caller that of the called program.
*> Fails if the compiler refuses EXTERNAL in a type declaration, or if each program has a REC-1 of its own.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTTYP23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-EXT TYPEDEF STRONG EXTERNAL.
   05 V PIC X(4).
01 REC-1 TYPE T-EXT.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "MAIN" TO V OF REC-1
    CALL "EXTTYPS23"
    DISPLAY "CALLER " V OF REC-1
    STOP RUN.
END PROGRAM EXTTYP23.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTTYPS23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-EXT TYPEDEF STRONG EXTERNAL.
   05 V PIC X(4).
01 REC-1 TYPE T-EXT.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "CALLED " V OF REC-1
    MOVE "SUBP" TO V OF REC-1
    GOBACK.
END PROGRAM EXTTYPS23.
