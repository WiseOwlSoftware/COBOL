*>--- conformance-case
*> id: suite23_invalid_key_transfer_of_control
*> rules: [GR-9.1.14-2, GR-9.1.14-3]
*> accept: {from: 2023}
*> requires: [A.3-31, A.3-32, A.3-35]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.14: "2) If the INVALID KEY phrase is specified in the input-output statement, any applicable
*> exception processing statements are not executed, and control is transferred to the imperative-statement
*> specified in the INVALID KEY phrase. If control is returned from the INVALID KEY phrase, control is then
*> transferred to the end of the input-output statement. 3) If the INVALID KEY phrase is not specified in the
*> input-output statement, any applicable exception processing statements are executed, and control is
*> transferred according to the rules for those statements. If control is returned from those statements or
*> there are no applicable exception processing statements, control is transferred to the end of the
*> input-output statement."
*> The invalid key condition is made to exist for each of READ, WRITE, REWRITE, DELETE and START on a relative
*> file with the record 1: with the phrase (PHRASE, then END, and the USE procedure not executed), without the
*> phrase on FA, which has a USE procedure (USE, then END), and without it on FB, which has none (END alone).
*> Fails if the USE procedure is executed for a statement with the phrase, is not executed for one without, or
*> if control does not go on after the statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23INVK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "S23INVKA.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS NUM FILE STATUS IS ST.
    SELECT FB ASSIGN TO "S23INVKB.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS NUM FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FA.
01 A-REC PIC X(3).
FD FB.
01 B-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 NUM PIC 9 VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
USE-P.
    DISPLAY "  USE " ST.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT FA FB
    MOVE "ONE" TO A-REC B-REC
    WRITE A-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    WRITE B-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE FA FB
    OPEN I-O FA FB
    DISPLAY "WITH THE PHRASE"
    MOVE 5 TO NUM
    READ FA INVALID KEY DISPLAY "  PHRASE " ST NOT INVALID KEY DISPLAY "  NOT INVALID" END-READ
    DISPLAY "  END READ"
    REWRITE A-REC INVALID KEY DISPLAY "  PHRASE " ST NOT INVALID KEY DISPLAY "  NOT INVALID" END-REWRITE
    DISPLAY "  END REWRITE"
    DELETE FA RECORD INVALID KEY DISPLAY "  PHRASE " ST NOT INVALID KEY DISPLAY "  NOT INVALID" END-DELETE
    DISPLAY "  END DELETE"
    START FA KEY IS EQUAL TO NUM INVALID KEY DISPLAY "  PHRASE " ST NOT INVALID KEY DISPLAY "  NOT INVALID" END-START
    DISPLAY "  END START"
    MOVE 1 TO NUM
    WRITE A-REC INVALID KEY DISPLAY "  PHRASE " ST NOT INVALID KEY DISPLAY "  NOT INVALID" END-WRITE
    DISPLAY "  END WRITE"
    DISPLAY "WITHOUT THE PHRASE"
    MOVE 5 TO NUM
    READ FA NOT INVALID KEY DISPLAY "  NOT INVALID" END-READ
    DISPLAY "  END READ"
    REWRITE A-REC NOT INVALID KEY DISPLAY "  NOT INVALID" END-REWRITE
    DISPLAY "  END REWRITE"
    DELETE FA RECORD NOT INVALID KEY DISPLAY "  NOT INVALID" END-DELETE
    DISPLAY "  END DELETE"
    START FA KEY IS EQUAL TO NUM NOT INVALID KEY DISPLAY "  NOT INVALID" END-START
    DISPLAY "  END START"
    MOVE 1 TO NUM
    WRITE A-REC NOT INVALID KEY DISPLAY "  NOT INVALID" END-WRITE
    DISPLAY "  END WRITE"
    DISPLAY "WITH NO PHRASE AND NO USE PROCEDURE"
    MOVE 5 TO NUM
    READ FB
    DISPLAY "  END READ " ST
    REWRITE B-REC
    DISPLAY "  END REWRITE " ST
    DELETE FB RECORD
    DISPLAY "  END DELETE " ST
    START FB KEY IS EQUAL TO NUM
    DISPLAY "  END START " ST
    MOVE 1 TO NUM
    WRITE B-REC
    DISPLAY "  END WRITE " ST
    CLOSE FA FB
    STOP RUN.
