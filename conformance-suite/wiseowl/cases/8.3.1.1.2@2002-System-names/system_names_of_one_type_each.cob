*>--- conformance-case
*> id: system_names_of_one_type_each
*> rules: [2002-GR-8.3.1.1.2-p3, 2002-GR-8.3.1.1.2.4-p1, 2002-GR-8.3.1.1.2.7-p1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.3.1.1.2 p3: "Within an implementation, a given system-name shall not belong to more than one of the following
*> types of system-names: device-name, feature-name, and switch-name." §2002:8.3.1.1.2.4 p1: "A device-name identifies
*> an input-output device." §2002:8.3.1.1.2.7 p1: "A feature-name identifies a feature of an input-output device."
*> §2002:12.2.6.2 SR8: "The implementor shall specify the names that are available for switch-name-1, feature-name-1,
*> and device-name-1". WiseOwl COBOL's determination (docs/CONFORMANCE.md 2002-DOC-B.1-152, 2002-DOC-B.1-153 and
*> 2002-DOC-B.1-154): each name is of one type. SYSOUT is a device, the standard output, and DISPLAY uses it; C01 is a
*> feature of a printer, the top of the next page, and WRITE ADVANCING uses it; SWITCH-3 is a switch, and SET uses it.
*> The program reads the printed file back and shows C01 as a form feed (^) between the two lines. The row of
*> the feature-name is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. SYSNAMES.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYSOUT IS OUT-DEV
    C01 IS TOP-OF-PAGE
    SWITCH-3 IS SW-3 ON STATUS IS SW-3-ON.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SYSNAMES.TXT" ORGANIZATION IS SEQUENTIAL.
    SELECT CHK ASSIGN TO "SYSNAMES.TXT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  PRT.
01  PRT-REC PIC X.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01 WS-EOF PIC X.
01 WS-N PIC 999.
01 WS-LINE PIC X(200).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "DEVICE" UPON OUT-DEV
    SET SW-3 TO ON
    IF SW-3-ON DISPLAY "SWITCH ON" ELSE DISPLAY "SWITCH OFF" END-IF
    OPEN OUTPUT PRT
    MOVE "A" TO PRT-REC
    WRITE PRT-REC BEFORE ADVANCING TOP-OF-PAGE
    MOVE "B" TO PRT-REC
    WRITE PRT-REC BEFORE ADVANCING TOP-OF-PAGE
    CLOSE PRT
    PERFORM DUMP-FILE
    STOP RUN.
DUMP-FILE.
    MOVE "N" TO WS-EOF MOVE 0 TO WS-N MOVE SPACES TO WS-LINE
    OPEN INPUT CHK
    PERFORM UNTIL WS-EOF = "Y"
        READ CHK
            AT END MOVE "Y" TO WS-EOF
            NOT AT END PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    CLOSE CHK
    DISPLAY "[" WS-LINE (1:WS-N) "]".
TAKE-BYTE.
    ADD 1 TO WS-N
    EVALUATE CHK-REC
        WHEN X"0A" MOVE "/" TO WS-LINE (WS-N:1)
        WHEN X"0D" SUBTRACT 1 FROM WS-N
        WHEN X"0C" MOVE "^" TO WS-LINE (WS-N:1)
        WHEN SPACE MOVE "." TO WS-LINE (WS-N:1)
        WHEN OTHER MOVE CHK-REC TO WS-LINE (WS-N:1)
    END-EVALUATE.
