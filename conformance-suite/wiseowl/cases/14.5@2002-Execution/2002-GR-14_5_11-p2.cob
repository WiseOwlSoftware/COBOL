*>--- conformance-case
*> id: 2002-GR-14_5_11-p2
*> rules: [2002-GR-14.5.11-p2]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.11 p2: "The operating system shall indicate an abnormal termination of the run unit if such a capability
*> exists within the operating system." WiseOwl COBOL's determination (docs/CONFORMANCE.md 2002-DOC-B.3-31): exit code 1
*> and a message on the standard error. The exit status is not judged here (the test
*> AnAbnormalEnd_IsIndicatedToTheOperatingSystem reads it); the output shows the abnormal end that the indication
*> belongs to: the fatal condition ends the run unit before the last DISPLAY. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ABNEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-I PIC 99 VALUE 7.
01 WS-T.
   05 WS-E PIC X OCCURS 3 TIMES VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE"
    DISPLAY WS-E (WS-I)
    DISPLAY "AFTER"
    STOP RUN.
