*>--- conformance-case
*> id: go_to_in_the_not_invalid_key_phrase
*> rules: [2002-GR-9.1.13-L2.2, 2014-GR-9.1.13-L2.2, GR-9.1.14-L2.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:9.1.13: after a successful completion control is transferred to the statement of the NOT INVALID KEY phrase,
*> and "If a procedure branching or conditional statement that causes explicit transfer of control is executed, control
*> is transferred in accordance with the rules for that statement; otherwise, upon completion of the execution of the
*> imperative-statement specified in the NOT INVALID KEY phrase, control is transferred to the end of the input-output
*> statement." §2014:9.1.13 has the same words, and §2023:9.1.14: "if control is returned from the NOT INVALID KEY
*> phrase, control is then transferred to the end of the input-output statement."
*> The first WRITE has a DISPLAY in the phrase and goes on after END-WRITE. The second has a GO TO: neither the DISPLAY
*> after its END-WRITE nor the paragraph between is executed. The READ has a GO TO in the phrase too.
*> Fails if control comes back to the end of the statement after the GO TO.
IDENTIFICATION DIVISION.
PROGRAM-ID. NIKGOTO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "nikgoto.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 RK PIC 9.
PROCEDURE DIVISION.
START-P.
    OPEN OUTPUT F
    MOVE 1 TO RK
    MOVE "ONE" TO F-REC
    WRITE F-REC
        INVALID KEY DISPLAY "INVALID"
        NOT INVALID KEY DISPLAY "PHRASE 1 " ST
    END-WRITE
    DISPLAY "END OF WRITE 1"
    MOVE 2 TO RK
    MOVE "TWO" TO F-REC
    WRITE F-REC
        INVALID KEY DISPLAY "INVALID"
        NOT INVALID KEY
            DISPLAY "PHRASE 2 " ST
            GO TO WRITTEN-P
    END-WRITE
    DISPLAY "END OF WRITE 2".
BETWEEN-P.
    DISPLAY "BETWEEN".
WRITTEN-P.
    DISPLAY "WRITTEN"
    CLOSE F
    OPEN INPUT F
    MOVE 2 TO RK
    READ F
        INVALID KEY DISPLAY "INVALID"
        NOT INVALID KEY GO TO READ-P
    END-READ
    DISPLAY "END OF READ".
BETWEEN-2-P.
    DISPLAY "BETWEEN 2".
READ-P.
    DISPLAY "READ " F-REC
    CLOSE F
    STOP RUN.
