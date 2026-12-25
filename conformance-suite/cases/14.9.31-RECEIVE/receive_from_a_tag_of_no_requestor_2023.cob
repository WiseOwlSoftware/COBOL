*>--- conformance-case
*> id: receive_from_a_tag_of_no_requestor_2023
*> rules: [GR-14.9.31.4-1, GR-14.9.31.4-5]
*> accept: {from: 2023}
*> requires: [A.3-4, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.31.4 GR1 b): "If the content of the message tag does not identify a requestor or is not a correct format for the MCS,
*> the RECEIVE statement is unsuccessful and the EC-MCS-INVALID-TAG exception condition is set to exist. If the content of the
*> message tag specifies a requestor that does not exist, the RECEIVE statement is unsuccessful and the EC-MCS-REQUESTOR-FAILED
*> exception condition is set to exist."
*> Each called program allocates a message tag without the INITIALIZED phrase, so its content is the
*> fill character of the INITIALIZE clause (§2023:14.9.3.4 GR9). No requestor has sent a message, so
*> the tag identifies none.
*> Whether a tag of such a content is in the null state, which is that of a tag that "contains no valid
*> message tag" (§2023:3.131), is the implementor's: only its MCS knows the format of a tag. For a NULL tag the
*> RECEIVE statement waits for a requestor (GR1 a), so the program executes none, and nothing is
*> refused wrongly. For a tag that is not NULL the statement is refused with one of the two conditions.
*> Fails if the RECEIVE for a tag that is not NULL is successful, waits, or gives another condition. A
*> compiler that receives from any requestor whatever the tag holds waits for ever.
>>TURN EC-MCS CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TAGNOREQ23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REFUSED PIC 9 VALUE 0.
01 WRONG PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    CALL "TAGFILLA23" USING REFUSED WRONG
    CALL "TAGFILLB23" USING REFUSED WRONG
    IF WRONG = 0 DISPLAY "NO TAG WRONGLY RECEIVED FROM" ELSE DISPLAY "TAG NOT REFUSED" END-IF
    STOP RUN.
END PROGRAM TAGNOREQ23.
IDENTIFICATION DIVISION.
PROGRAM-ID. TAGFILLA23.
OPTIONS.
    INITIALIZE ALL TO X"41".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T USAGE MESSAGE-TAG BASED.
01 BUF PIC X(8).
01 LEN PIC 9(4).
LINKAGE SECTION.
01 REFUSED PIC 9.
01 WRONG PIC 9.
PROCEDURE DIVISION USING REFUSED WRONG.
MAIN-P.
    ALLOCATE T
    IF T NOT = NULL
      RECEIVE FROM T GIVING BUF LEN
        ON EXCEPTION
          IF FUNCTION EXCEPTION-STATUS = "EC-MCS-INVALID-TAG" OR "EC-MCS-REQUESTOR-FAILED"
            ADD 1 TO REFUSED
          ELSE
            ADD 1 TO WRONG
          END-IF
        NOT ON EXCEPTION ADD 1 TO WRONG
      END-RECEIVE
    END-IF
    GOBACK.
END PROGRAM TAGFILLA23.
IDENTIFICATION DIVISION.
PROGRAM-ID. TAGFILLB23.
OPTIONS.
    INITIALIZE ALL TO X"42".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T USAGE MESSAGE-TAG BASED.
01 BUF PIC X(8).
01 LEN PIC 9(4).
LINKAGE SECTION.
01 REFUSED PIC 9.
01 WRONG PIC 9.
PROCEDURE DIVISION USING REFUSED WRONG.
MAIN-P.
    ALLOCATE T
    IF T NOT = NULL
      RECEIVE FROM T GIVING BUF LEN
        ON EXCEPTION
          IF FUNCTION EXCEPTION-STATUS = "EC-MCS-INVALID-TAG" OR "EC-MCS-REQUESTOR-FAILED"
            ADD 1 TO REFUSED
          ELSE
            ADD 1 TO WRONG
          END-IF
        NOT ON EXCEPTION ADD 1 TO WRONG
      END-RECEIVE
    END-IF
    GOBACK.
END PROGRAM TAGFILLB23.
