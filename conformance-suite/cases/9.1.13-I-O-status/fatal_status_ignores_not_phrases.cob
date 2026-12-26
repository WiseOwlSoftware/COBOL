*>--- conformance-case
*> id: fatal_status_ignores_not_phrases
*> rules: [GR-9.1.13.1-p3, GR-9.1.14-L2.1, 2014-GR-9.1.12-p3, 2014-GR-9.1.13-L2.1, 2002-GR-9.1.12-p3, 2002-GR-9.1.13-L2.1,
*>    2002-GR-14.6.2-p1, 2014-GR-14.7.2-p1, GR-14.7.3-p1,
*>    GR-14.6.13.1.6-T13.56, 2014-GR-14.6.12.1.5-T14.42,
*>    2002-GR-14.5.12.1.5-T14.32,
*>    GR-14.7.2-p1,
*>    2002-GR-9.1.13-p3,
*>    2014-GR-9.1.13-p3,
*>    2014-GR-9.1.12-p5,
*>    2014-GR-14.9.26.3-6,
*>    2002-GR-14.8.26.3-6,
*>    2014-GR-14.9.29.3-13,
*>    2002-GR-14.8.29.3-12, GR-14.9.27.4-8]
*> accept: {from: 2002}
*> requires: [A.3-35, A.4.12]
*> source-format: free
*>---
*> §2014:9.1.12 p3: "Certain classes of I-O status values indicate fatal exception conditions. These are: any that begin
*> with the digit 3 or 4", and "Any NOT AT END or NOT INVALID KEY phrase specified for that statement is ignored." The
*> implementor's action comes "after the execution of any applicable USE EXCEPTION procedure", so a USE procedure that leaves
*> by RESUME leaves it nothing to decide.
*> §2014:9.1.13: on "an unsuccessful completion that is not an invalid key condition, control is transferred according to
*> the rules of any USE EXCEPTION file procedure associated with the file connector or USE EXCEPTION exception-name procedure
*> associated with an EC-I-O exception condition that was raised".
*> F has a file procedure: 35 (the file is not there), then a READ with both AT END phrases, 47. G has none and the condition
*> of its statements is checked, so the exception-name procedure is executed: a READ and a REWRITE with both INVALID KEY
*> phrases, 47 and 49. No phrase is executed in any of them. The last READ is successful and executes NOT INVALID KEY.
IDENTIFICATION DIVISION.
PROGRAM-ID. FATALNOT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "fatalnot-absent.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
    SELECT G ASSIGN TO "fatalnotg.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
FD G.
01 S PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(2) VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D1-P.
    DISPLAY "FILE PROCEDURE " FS
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
D2-P.
    DISPLAY "EC PROCEDURE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
    OPEN INPUT F
    DISPLAY "READ SEQUENTIAL"
    READ F
        AT END DISPLAY "AT END"
        NOT AT END DISPLAY "NOT AT END"
    END-READ
    OPEN OUTPUT G
    MOVE "AAAA" TO S
    WRITE S
        INVALID KEY DISPLAY "INVALID KEY"
        NOT INVALID KEY DISPLAY "WRITTEN " FS
    END-WRITE
    DISPLAY "READ RANDOM"
    READ G
        INVALID KEY DISPLAY "INVALID KEY"
        NOT INVALID KEY DISPLAY "NOT INVALID KEY"
    END-READ
    CLOSE G
    OPEN INPUT G
    DISPLAY "REWRITE"
    MOVE "BBBB" TO S
    REWRITE S
        INVALID KEY DISPLAY "INVALID KEY"
        NOT INVALID KEY DISPLAY "NOT INVALID KEY"
    END-REWRITE
    READ G
        INVALID KEY DISPLAY "INVALID KEY"
        NOT INVALID KEY DISPLAY "READ " FS " " S
    END-READ
    CLOSE G
    STOP RUN.
