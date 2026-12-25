*>--- conformance-case
*> id: exception_perform_and_invalid_key_phrases
*> rules: [GR-9.1.13.1-p5, GR-9.1.14-2, GR-9.1.14-3, GR-14.9.30.4-24]
*> accept: {from: 2023}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2023:9.1.13.1: "If the exception condition EC-I-O-AT-END or EC-I-O-INVALID-KEY exists and the input-output
*> statement that caused the exception condition to exist is specified with an AT END or INVALID KEY phrase
*> respectively, no other applicable exception processing statements shall be executed." §2023:9.1.14 GR2: "If the
*> INVALID KEY phrase is specified in the input-output statement, any applicable exception processing statements are
*> not executed"; GR3: if it is not specified, they "are executed". The WHEN phrase of an exception-checking PERFORM
*> statement holds such statements. Each PERFORM here names the condition of its READ, so its checking is enabled
*> (§2023:14.9.28.4 GR14):
*>  1. at the end of the file, with an AT END phrase: the phrase, and not the WHEN phrase;
*>  2. an absent record, with an INVALID KEY phrase: the phrase, and not the WHEN phrase;
*>  3. the same without a phrase: the WHEN phrase, and then the next statement, for the condition is nonfatal
*>     (§2023:14.9.28.4 GR20).
*>  4. at the end of the file, without an AT END phrase: the WHEN phrase, and then the next statement (§2023:14.9.30.4
*>     GR24 d).
*> Fails if a phrase leaves the WHEN phrase in effect beside it (1, 2), or if an invalid key condition is offered to
*> USE procedures alone (3), or an at end condition (4).
IDENTIFICATION DIVISION.
PROGRAM-ID. EXPERIVK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "EXPERIVK.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS NUM FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 NUM PIC 9.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 1 TO NUM
    MOVE "ONE" TO F-REC
    WRITE F-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE F
    OPEN INPUT F
    READ F NEXT RECORD AT END DISPLAY "NO RECORD" END-READ
    PERFORM
        READ F NEXT RECORD
            AT END DISPLAY "1 PHRASE " ST
        END-READ
        DISPLAY "1 AFTER"
    WHEN EC-I-O-AT-END
        DISPLAY "1 WHEN " ST
    END-PERFORM
    PERFORM
        MOVE 5 TO NUM
        READ F
            INVALID KEY DISPLAY "2 PHRASE " ST
        END-READ
        DISPLAY "2 AFTER"
    WHEN EC-I-O-INVALID-KEY
        DISPLAY "2 WHEN " ST
    END-PERFORM
    PERFORM
        MOVE 5 TO NUM
        READ F
        DISPLAY "3 AFTER"
    WHEN EC-I-O-INVALID-KEY
        DISPLAY "3 WHEN " ST
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    READ F NEXT RECORD AT END DISPLAY "NO RECORD" END-READ
    PERFORM
        READ F NEXT RECORD
        DISPLAY "4 AFTER"
    WHEN EC-I-O-AT-END
        DISPLAY "4 WHEN " ST
    END-PERFORM
    CLOSE F
    STOP RUN.
