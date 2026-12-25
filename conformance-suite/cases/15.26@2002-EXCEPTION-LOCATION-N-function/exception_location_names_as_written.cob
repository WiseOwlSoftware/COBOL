*>--- conformance-case
*> id: exception_location_names_as_written
*> rules: [2002-RV-15.25.2-2, 2002-RV-15.26.2-2, 2002-RV-15.26-p2,
*>    2014-RV-15.27.2-2, 2014-RV-15.28.2-2, 2014-RV-15.28-p1,
*>    2014-RV-15.28-p2, RV-15.30.3-2, RV-15.31.3-2, 2002-RV-15.25-p1, 2002-RV-15.26-p1,
*>    RV-15.31.1-p1, 2014-RV-15.27-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:15.25.2 RV2 and §2002:15.26.2 RV2 with LOCATION: with no
*> exception raised one space; otherwise the name of the runtime
*> element, the procedure-name and an identifier of the line, the names
*> "exactly as specified in the source element", so in the case they are
*> written in. Each form of the second part: a paragraph in a section, no
*> name at all, a paragraph alone, a section alone; and a condition
*> propagated from a program names that program and its paragraph.
*> DISPLAY-OF takes an argument of class national alone, so its
*> references are refused if EXCEPTION-LOCATION-N is not national.
*> Fails if the names are put in upper case, if a separator is missing,
*> if the activating program is named for the propagated condition, or
*> if no line follows.
>>TURN EC-USER CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. Nam-Main.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PART PIC 99.
01 LOC PIC X(80).
01 LOCN PIC X(80).
01 LE PIC Z9.
PROCEDURE DIVISION.
Upper-S SECTION.
Start-Up.
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) TO LE.
    DISPLAY "LENGTH   " LE.
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) TO LE.
    DISPLAY "LENGTH N " LE.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC.
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO LOCN.
    IF LOC = SPACES AND LOCN = SPACES
        DISPLAY "NO EXCEPTION, SPACES"
    ELSE
        DISPLAY "NO EXCEPTION, OTHER"
    END-IF.
    RAISE EXCEPTION EC-USER-A.
    MOVE 31 TO PART.
    PERFORM SHOW-IT.
    CALL "Nam-None".
    MOVE 12 TO PART.
    PERFORM SHOW-IT.
    CALL "Nam-Para".
    MOVE 21 TO PART.
    PERFORM SHOW-IT.
    CALL "Nam-Sect".
    MOVE 21 TO PART.
    PERFORM SHOW-IT.
    CALL "Nam-Prop".
    MOVE 21 TO PART.
    PERFORM SHOW-IT.
    STOP RUN.
SHOW-IT.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC.
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO LOCN.
    DISPLAY "LOCATION   [" LOC (1:PART) "]".
    DISPLAY "LOCATION-N [" LOCN (1:PART) "]".
    IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) > PART
      AND FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) > PART
        DISPLAY "A LINE FOLLOWS"
    ELSE
        DISPLAY "NO LINE FOLLOWS"
    END-IF.
END PROGRAM Nam-Main.
IDENTIFICATION DIVISION.
PROGRAM-ID. Nam-None.
PROCEDURE DIVISION.
    RAISE EXCEPTION EC-USER-B.
END PROGRAM Nam-None.
IDENTIFICATION DIVISION.
PROGRAM-ID. Nam-Para.
PROCEDURE DIVISION.
Only-Para.
    RAISE EXCEPTION EC-USER-C.
END PROGRAM Nam-Para.
IDENTIFICATION DIVISION.
PROGRAM-ID. Nam-Sect.
PROCEDURE DIVISION.
Only-Sect SECTION.
    RAISE EXCEPTION EC-USER-D.
END PROGRAM Nam-Sect.
IDENTIFICATION DIVISION.
PROGRAM-ID. Nam-Prop.
PROCEDURE DIVISION RAISING EC-USER-E.
Back-Para.
    GOBACK RAISING EXCEPTION EC-USER-E.
END PROGRAM Nam-Prop.
