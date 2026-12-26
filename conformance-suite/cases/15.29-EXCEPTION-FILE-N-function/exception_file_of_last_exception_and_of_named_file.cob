*>--- conformance-case
*> id: exception_file_of_last_exception_and_of_named_file
*> rules: [RV-15.28.1-p1, AR-15.28.3-1, RV-15.28.4-1, RV-15.29.1-p1,
*>    RV-15.29.1-p2, RV-15.29.1-p3, AR-15.29.3-1, RV-15.29.4-1,
*>    RV-15.29.4-2, RV-15.6-T21.23, FMT-15.28.2, FMT-15.29.2, GR-9.1.13.1-p1,
*>    RV-15.28.4-2, RV-15.28.1-p2, RV-15.6-T21.22]
*> accept: {from: 2023}
*> requires: [A.4.12, A.3-46]
*> source-format: free
*>---
*> Each line shows EXCEPTION-FILE and, through DISPLAY-OF, which takes
*> a national argument only, EXCEPTION-FILE-N, each between brackets,
*> with the lengths of both.
*> §2023:15.28.4 RV1, 15.29.4 RV1, no argument. a) The last exception
*> status is not an EC-I-O condition: 00, before any exception and
*> after a size error. b) A RAISE statement, a GOBACK and an EXIT
*> PROGRAM whose RAISING phrase names an EC-I-O exception-name: two
*> spaces. c) Otherwise the I-O status and the file-name as the SELECT
*> clause writes it: 10 at the end of Short-File, 35 for the missing
*> Miss-F. That OPEN stands before the GOBACK and before the EXIT too, so
*> the two spaces of each are not those of the statement before.
*> §2023:15.29.4 RV2, a file named in an FD: two spaces for a file
*> never accessed, else the status and name of that file, whichever
*> file the last exception belongs to: Miss-F, whose OPEN failed, and
*> Shut-F, which was never opened and of which a READ was attempted, with
*> the I-O status 47 (§2023:9.1.13.7 item 7). Short-File after its first
*> OPEN, which succeeds, has been opened: 00 and the name, though no
*> exception has occurred.
*> Fails if the value is the name in capitals, if a file of the
*> argument is not told from the last one, or if a condition only named
*> gives the last status.
>>TURN EC-I-O EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCFILES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT Short-File ASSIGN TO "excshort.dat".
    SELECT Miss-F ASSIGN TO "excmiss.dat".
    SELECT Idle-F ASSIGN TO "excidle.dat".
    SELECT Shut-F ASSIGN TO "excshut.dat".
DATA DIVISION.
FILE SECTION.
FD Short-File.
01 SHORT-REC PIC X(5).
FD Miss-F.
01 MISS-REC PIC X(5).
FD Idle-F.
01 IDLE-REC PIC X(5).
FD Shut-F.
01 SHUT-REC PIC X(5).
WORKING-STORAGE SECTION.
01 N1 PIC 9 VALUE 9.
01 NX PIC X(20).
01 L PIC 99.
01 LN PIC 99.
01 LE PIC Z9.
01 LNE PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O.
H-P.
    PERFORM SHOW-LAST
    RESUME AT NEXT STATEMENT.
SHOW-LAST.
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N) TO NX
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE) TO L
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N) TO LN
    MOVE L TO LE
    MOVE LN TO LNE
    DISPLAY "LAST [" FUNCTION EXCEPTION-FILE "] [" NX (1:LN) "]"
        LE LNE.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    PERFORM SHOW-LAST
    OPEN OUTPUT Short-File
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(Short-File))
        TO NX
    DISPLAY "OPENED [" FUNCTION EXCEPTION-FILE(Short-File)
        "] [" NX "]"
    MOVE "HELLO" TO SHORT-REC
    WRITE SHORT-REC
    CLOSE Short-File
    OPEN INPUT Short-File
    READ Short-File
    DISPLAY "AT END"
    READ Short-File
    DISPLAY "OPEN OF NO FILE"
    OPEN INPUT Miss-F
    DISPLAY "READ OF A FILE NOT OPEN"
    READ Shut-F
    DISPLAY "FILES NAMED"
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(Short-File))
        TO NX
    DISPLAY "[" FUNCTION EXCEPTION-FILE(Short-File) "] [" NX "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(Miss-F)) TO NX
    DISPLAY "[" FUNCTION EXCEPTION-FILE(Miss-F) "] [" NX "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(Idle-F)) TO NX
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N(Idle-F)) TO LNE
    DISPLAY "[" FUNCTION EXCEPTION-FILE(Idle-F) "] [" NX "]" LNE
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(Shut-F)) TO NX
    DISPLAY "[" FUNCTION EXCEPTION-FILE(Shut-F) "] [" NX "]"
    DISPLAY "RAISE"
    RAISE EXCEPTION EC-I-O-AT-END
    DISPLAY "OPEN OF NO FILE"
    OPEN INPUT Miss-F
    DISPLAY "GOBACK"
    CALL "EXCFGOB"
    DISPLAY "OPEN OF NO FILE"
    OPEN INPUT Miss-F
    DISPLAY "EXIT"
    CALL "EXCFEXI"
    DISPLAY "SIZE ERROR"
    ADD 1 TO N1 ON SIZE ERROR PERFORM SHOW-LAST END-ADD
    CLOSE Short-File
    STOP RUN.
END PROGRAM EXCFILES.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCFGOB.
PROCEDURE DIVISION.
    GOBACK RAISING EXCEPTION EC-I-O-AT-END.
END PROGRAM EXCFGOB.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCFEXI.
PROCEDURE DIVISION.
    EXIT PROGRAM RAISING EXCEPTION EC-I-O-AT-END.
END PROGRAM EXCFEXI.
