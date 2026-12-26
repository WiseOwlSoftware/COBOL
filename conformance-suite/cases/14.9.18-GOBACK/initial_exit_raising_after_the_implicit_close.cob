*>--- conformance-case
*> id: initial_exit_raising_after_the_implicit_close
*> rules: [2002-GR-14.8.13.3-6, 2014-GR-14.9.13.3-6, GR-14.9.18.4-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:14.8.13.3 GR6 (§2014:14.9.13.3 GR6, §2023:14.9.18.4 GR2): when an initial program ends, "an implicit
*> CANCEL statement referencing that program is executed upon return to the calling runtime element", and the
*> condition of the RAISING phrase "exists after the execution of that implicit CANCEL statement". The initial
*> program reads its file to the end, which gives the I-O status 10, and leaves it open. The CANCEL statement
*> closes it (§2023:14.9.5.4 GR9), which puts 00 into GST, a global item of the container. The procedure for
*> EC-USER-LEFT runs after that and shows 00, for EXIT PROGRAM and for GOBACK. A compiler that raises the condition
*> ahead of the CANCEL shows 10.
>>TURN EC-USER-LEFT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RAISCLO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GST PIC XX GLOBAL.
01 OP PIC X GLOBAL.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-LEFT.
D1-P.
    DISPLAY "RAISED " GST.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    MOVE "E" TO OP
    CALL "RAISCLOS"
    DISPLAY "BACK"
    MOVE "G" TO OP
    CALL "RAISCLOS"
    DISPLAY "BACK"
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. RAISCLOS IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT KF ASSIGN TO "raisclo.dat" FILE STATUS IS GST.
DATA DIVISION.
FILE SECTION.
FD KF.
01 KR PIC X(4).
PROCEDURE DIVISION RAISING EC-USER-LEFT.
SUB-P.
    OPEN OUTPUT KF
    MOVE "KKKK" TO KR
    WRITE KR
    CLOSE KF
    OPEN INPUT KF
    READ KF
        AT END DISPLAY "NO RECORD"
    END-READ
    READ KF
        AT END DISPLAY "AT END " GST
    END-READ
    IF OP = "E"
        EXIT PROGRAM RAISING EXCEPTION EC-USER-LEFT
    END-IF
    GOBACK RAISING EXCEPTION EC-USER-LEFT.
END PROGRAM RAISCLOS.
END PROGRAM RAISCLO.
