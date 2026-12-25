*>--- conformance-case
*> id: exception_perform_and_a_status_not_invalid_key
*> rules: [GR-9.1.14-L2.1]
*> accept: {from: 2023}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*>---
*> §2023:9.1.14: "If the I-O status indicates an unsuccessful completion that is not an invalid key condition, control
*> is transferred according to the rules of any applicable exception processing statements associated with an EC-I-O
*> exception condition that was raised. If control is returned from those statements, then control is transferred to
*> the end of the input-output statement."
*> P and Q are two file connectors of one relative file. P has its record 1 locked. READ Q of that record has an INVALID
*> KEY phrase; the status is 51, whose condition is EC-I-O-RECORD-OPERATION and no invalid key condition. The WHEN
*> phrase of the exception-checking PERFORM statement names it, so its statements are executed, the INVALID KEY phrase
*> is not, and the statement after the READ follows, for the condition is nonfatal (§2023:14.9.28.4 GR20).
*> Fails if an INVALID KEY phrase takes the WHEN phrase out of effect for every status, or if the phrase is executed for
*> any unsuccessful status.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXPERNIK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT P ASSIGN TO "EXPERNIK.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KP
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT Q ASSIGN TO "EXPERNIK.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KQ
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS SQ.
DATA DIVISION.
FILE SECTION.
FD P.
01 P-REC PIC X(3).
FD Q.
01 Q-REC PIC X(3).
WORKING-STORAGE SECTION.
01 KP PIC 9 VALUE 1.
01 KQ PIC 9 VALUE 1.
01 SQ PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT P
    MOVE "ONE" TO P-REC
    WRITE P-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE P
    OPEN I-O P
    OPEN INPUT Q
    READ P WITH LOCK INVALID KEY DISPLAY "NO RECORD" END-READ
    PERFORM
        READ Q
            INVALID KEY DISPLAY "PHRASE " SQ
            NOT INVALID KEY DISPLAY "NOT PHRASE " SQ
        END-READ
        DISPLAY "AFTER"
    WHEN EC-I-O-RECORD-OPERATION
        DISPLAY "WHEN " SQ
    END-PERFORM
    CLOSE P Q
    STOP RUN.
