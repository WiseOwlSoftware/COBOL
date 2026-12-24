*>--- conformance-case
*> id: 2002-SR-8_4_5-p7
*> rules: [2002-SR-8.4.5-p7]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.4.5 p7: "A cd-name (obsolete element) may be referenced only by statements and entries in the source element
*> that contains the communication section in which it is declared" Two programs, one contained in the other, each have
*> a communication description entry of the same name, and each ACCEPT MESSAGE COUNT statement uses the entry of its own
*> program: the status key of the outer entry keeps ZZ while the inner program runs, and is set by the outer statement.
*> A compiler that takes the name as global, or that refuses the second declaration, prints another line or fails. The
*> test 2002-SR-8_4_5-p7-2 holds the refusal of a reference to the entry of another program.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDLOCAL.
DATA DIVISION.
COMMUNICATION SECTION.
CD  CDX FOR INPUT
    SYMBOLIC QUEUE IS X-QUEUE
    STATUS KEY IS X-STAT.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "ZZ" TO X-STAT
    CALL "INNERP"
    DISPLAY "OUTER KEY AFTER INNER [" X-STAT "]"
    MOVE SPACES TO X-QUEUE
    ACCEPT CDX MESSAGE COUNT
    IF X-STAT = "ZZ"
        DISPLAY "OUTER CD NOT USED"
    ELSE
        DISPLAY "OUTER CD USED"
    END-IF
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. INNERP.
DATA DIVISION.
COMMUNICATION SECTION.
CD  CDX FOR INPUT
    SYMBOLIC QUEUE IS X-QUEUE
    STATUS KEY IS X-STAT.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "ZZ" TO X-STAT
    MOVE SPACES TO X-QUEUE
    ACCEPT CDX MESSAGE COUNT
    IF X-STAT = "ZZ"
        DISPLAY "INNER CD NOT USED"
    ELSE
        DISPLAY "INNER CD USED"
    END-IF
    EXIT PROGRAM.
END PROGRAM INNERP.
END PROGRAM CDLOCAL.
