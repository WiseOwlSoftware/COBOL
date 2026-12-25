*>--- conformance-case
*> id: pb9242_when_open_mode_enables_no_other_mode
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-18, GR-14.9.49.4-6, FMT-14.9.28.2,
*>    GR-14.9.28.4-19]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-46]
*> source-format: free
*>---
*> A WHEN phrase that names an open mode or a file enables no checking for a file in another mode or for
*> another file, so WHEN OTHER does not process that file's conditions (kb/Work PB9242).
*>
*> THE RULES:
*>  §2023:14.9.28.4 GR14 - "an implicit TURN directive for exception-name-1 or exception-name-2 is assumed
*>    before the first statement in imperative-statement-1": a phrase that names an open mode or file-name-1
*>    has neither name. "If the WHEN OTHER phrase is used, only those exception conditions that are enabled
*>    at the point at which they are detected are processed by the WHEN OTHER phrase."
*>  §2023:14.6.13.1.1 - "if checking for an exception that occurs is not enabled, no exception condition is
*>    raised".
*>  §2023:14.9.49.4 GR6 - the USE procedure is executed when the condition "did not match the criteria in any
*>    WHEN phrases within that PERFORM statement".
*>
*> F and G are empty, so each READ ends with status 10, which is nonfatal: the USE procedure of the file
*> displays "USE 10" and execution continues after the READ.
*>  A, B, C: F is open INPUT; the phrases name OUTPUT, I-O and EXTEND. No phrase matches and nothing is
*>    enabled: "USE 10", "x AFTER 10". WHEN COMMON of A has no WHEN phrase to follow (GR19).
*>  D: F is open I-O and the phrase names INPUT: the same.
*>  E: the phrase names the file G and the READ is of F: the same.
*>  G: an inner PERFORM with OUTPUT and WHEN OTHER in an outer one with EXTEND and WHEN OTHER. Neither mode is
*>    the file's, so neither WHEN OTHER takes the condition: "USE 10", "G AFTER 10".
*>  H (control): a TURN directive enables EC-I-O-AT-END. WHEN OTHER processes the condition and the USE
*>    procedure is ignored (GR18): "H OTHER", "H AFTER 10".
*>
*> WHY EACH LEG CAN FAIL: a compiler that lets the phrase enable EC-I-O for every file displays "x OTHER" in
*> place of "USE 10".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9242A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb9242af.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS F-ST.
    SELECT G ASSIGN TO "pb9242ag.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS G-ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
FD G.
01 G-REC PIC X(4).
WORKING-STORAGE SECTION.
01 F-ST PIC XX.
01 G-ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-F SECTION.
    USE AFTER ERROR PROCEDURE ON F G.
D-F-P.
    DISPLAY "USE " F-ST.
END DECLARATIVES.
MAIN SECTION.
M.
    OPEN OUTPUT F
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "A AFTER " F-ST
    WHEN EXCEPTION OUTPUT
        DISPLAY "A WHEN"
    WHEN OTHER
        DISPLAY "A OTHER"
    WHEN COMMON
        DISPLAY "A COMMON"
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "B AFTER " F-ST
    WHEN EXCEPTION I-O
        DISPLAY "B WHEN"
    WHEN OTHER
        DISPLAY "B OTHER"
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "C AFTER " F-ST
    WHEN EXCEPTION EXTEND
        DISPLAY "C WHEN"
    WHEN OTHER
        DISPLAY "C OTHER"
    END-PERFORM
    CLOSE F
    OPEN I-O F
    PERFORM
        READ F
        DISPLAY "D AFTER " F-ST
    WHEN EXCEPTION INPUT
        DISPLAY "D WHEN"
    WHEN OTHER
        DISPLAY "D OTHER"
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "E AFTER " F-ST
    WHEN EXCEPTION G
        DISPLAY "E WHEN"
    WHEN OTHER
        DISPLAY "E OTHER"
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        PERFORM
            READ F
            DISPLAY "G AFTER " F-ST
        WHEN EXCEPTION OUTPUT
            DISPLAY "G INNER WHEN"
        WHEN OTHER
            DISPLAY "G INNER OTHER"
        END-PERFORM
    WHEN EXCEPTION EXTEND
        DISPLAY "G OUTER WHEN"
    WHEN OTHER
        DISPLAY "G OUTER OTHER"
    END-PERFORM
    CLOSE F
    >>TURN EC-I-O-AT-END CHECKING ON
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "H AFTER " F-ST
    WHEN EXCEPTION OUTPUT
        DISPLAY "H WHEN"
    WHEN OTHER
        DISPLAY "H OTHER"
    END-PERFORM
    CLOSE F
    STOP RUN.
END PROGRAM PB9242A.
