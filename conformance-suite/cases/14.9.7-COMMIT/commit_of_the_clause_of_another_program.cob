*>--- conformance-case
*> id: commit_of_the_clause_of_another_program
*> rules: [GR-14.9.7.4-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-34, A.4.3]
*> source-format: free
*>---
*> §2023:14.9.7.4 GR3: "The execution of the COMMIT statement permanently applies any changes made to the files specified in
*> all the active APPLY COMMIT clauses".
*> F is in the clause of COMOTHM, which writes KEPT and calls COMOTHS. The clause of COMOTHS names G, and COMOTHS executes the
*> COMMIT. The clause of COMOTHM is active too, so KEPT is permanent, and the ROLLBACK that follows takes away only GONE.
*> Fails if COMMIT commits the clause of the program alone that executes it: then the ROLLBACK undoes KEPT as well.
IDENTIFICATION DIVISION.
PROGRAM-ID. COMOTHM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "comothf.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 AT-THE-END PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    WRITE FR FROM "KEPT"
    CLOSE F
    CALL "COMOTHS"
    OPEN EXTEND F
    WRITE FR FROM "GONE"
    CLOSE F
    ROLLBACK
    OPEN INPUT F
    DISPLAY "OPEN " FS
    IF FS = "00"
        PERFORM UNTIL AT-THE-END = "Y"
            READ F
                AT END MOVE "Y" TO AT-THE-END
                NOT AT END DISPLAY "RECORD " FR
            END-READ
        END-PERFORM
        CLOSE F
    END-IF
    STOP RUN.
END PROGRAM COMOTHM.
IDENTIFICATION DIVISION.
PROGRAM-ID. COMOTHS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT G ASSIGN TO "comothg.dat"
        ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON G.
DATA DIVISION.
FILE SECTION.
FD G.
01 GR PIC X(4).
PROCEDURE DIVISION.
P1.
    OPEN OUTPUT G
    WRITE GR FROM "SUBR"
    CLOSE G
    COMMIT
    GOBACK.
END PROGRAM COMOTHS.
