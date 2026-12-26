*>--- conformance-case
*> id: two_records_of_one_external_type
*> rules: [GR-13.18.22.4-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.22.4 GR3: "If a type declaration is specified with the EXTERNAL phrase, the record descriptions in which it
*> is specified are also external and subject to the same rules."
*> R-1 and R-2 are both described with the external type T, in each of the two programs, and have no EXTERNAL clause of
*> their own. Each is an external record, and each a record of its own: "the externalized name of the file connector or
*> record is the name specified in the file description entry or the data-name format of the entry-name clause" (GR5).
*> A compiler that finds the storage by the type-name has one storage for both and displays TWO2 TWO2 and NEW2 NEW2; one
*> that makes the first record alone external does not display TWO2 in XTPAIRS.
IDENTIFICATION DIVISION.
PROGRAM-ID. XTPAIRM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T TYPEDEF EXTERNAL.
    05 V PIC X(4).
01 R-1 TYPE T.
01 R-2 TYPE T.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ONE1" TO V OF R-1
    MOVE "TWO2" TO V OF R-2
    CALL "XTPAIRS"
    DISPLAY "CALLER " V OF R-1 " " V OF R-2
    STOP RUN.
END PROGRAM XTPAIRM.
IDENTIFICATION DIVISION.
PROGRAM-ID. XTPAIRS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T TYPEDEF EXTERNAL.
    05 V PIC X(4).
01 R-1 TYPE T.
01 R-2 TYPE T.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "CALLED " V OF R-1 " " V OF R-2
    MOVE "NEW1" TO V OF R-1
    MOVE "NEW2" TO V OF R-2
    GOBACK.
END PROGRAM XTPAIRS.
