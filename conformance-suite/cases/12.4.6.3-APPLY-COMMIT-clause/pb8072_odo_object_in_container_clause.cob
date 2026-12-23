*>--- conformance-case
*> id: pb8072_odo_object_in_container_clause
*> rules: [SR-12.4.6.3.3-8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.6.3.3 SR8: "... or have been specified in identifiers already subject to the same or another APPLY COMMIT
*> clause." G-N is specified in the clause of the containing program.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC12A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON G-N.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G-N PIC 9 GLOBAL VALUE 3.
PROCEDURE DIVISION.
    CALL "FXC12B"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC12B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON T.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T. 05 TE PIC X OCCURS 1 TO 5 DEPENDING ON G-N VALUE "A".
PROCEDURE DIVISION.
    DISPLAY "OK"
    GOBACK.
END PROGRAM FXC12B.
END PROGRAM FXC12A.
