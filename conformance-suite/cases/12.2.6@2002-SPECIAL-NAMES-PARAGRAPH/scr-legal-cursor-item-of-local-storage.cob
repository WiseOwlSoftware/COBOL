*>--- conformance-case
*> id: scr-legal-cursor-item-of-local-storage
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-cursor-item-of-local-storage.in
*> source-format: free
*>---
*> §2002:12.2.6.2 SR25: "Data-name-1 shall be described in the working-storage or local-storage section as either an
*> elementary unsigned integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric
*> group item consisting of two elementary unsigned integers of 3 digits described implicitly or explicitly as usage
*> display." The legal side for the local-storage section: the first program describes the item of its CURSOR clause
*> there as an elementary item, the program it calls as a group.
*> Each item has a VALUE clause for line 3 column 1, the start of the second input item, so the keys go there
*> (§2002:14.8.1.3 GR18: "the initial cursor position is that represented by the value of the cursor locator at the
*> beginning of the execution of the ACCEPT screen statement"). A compiler that refuses the section does not
*> translate the program, and one that does not read the item gives the keys to the first input item.
*> The later texts have the same rule: §2014:12.3.6.2 SR29, §2023:12.3.7.3 SR29.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY002.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS LS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-CUR PIC 9(6) VALUE 003001.
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A.
    05  LINE 3 COLUMN 1 PIC X(2) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ELEMENTARY, FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ELEMENTARY, SECOND ITEM=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    CALL "RBY003" END-CALL
    STOP RUN.
END PROGRAM RBY002.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY003.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS LS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-CUR.
    05  LS-LINE PIC 9(3) VALUE 3.
    05  LS-COLUMN PIC 9(3) VALUE 1.
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A.
    05  LINE 3 COLUMN 1 PIC X(2) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP, FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP, SECOND ITEM=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM RBY003.
