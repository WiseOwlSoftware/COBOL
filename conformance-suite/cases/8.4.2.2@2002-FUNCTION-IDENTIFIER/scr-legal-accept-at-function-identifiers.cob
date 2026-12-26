*>--- conformance-case
*> id: scr-legal-accept-at-function-identifiers
*> rules: [2002-SR-8.4.2.2.2-10, 2014-SR-8.4.2.2.2-12, SR-8.4.3.2.3-12, 2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5,
*>    SR-14.9.1.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-accept-at-function-identifiers.in
*> source-format: free
*>---
*> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be unsigned integer data items." An identifier may be a
*> function-identifier (§2002:8.4.2.1.1, format 1), which "references a temporary data item" (§2002:8.4.2.2.3 GR1).
*> §2002:8.4.2.2.2 SR10: "An integer function other than the integer form of the ABS function shall not be specified
*> where an unsigned integer is required", so the integer form of ABS may be written in the two phrases. The result of
*> a user-defined function is an item with the description of its RETURNING item, here PIC 9(2).
*> The position of the input item is read from the cursor locator: the enter key ends the ACCEPT with no other key, so
*> the cursor is where the statement puts it, at the start of the input item (§2002:14.8.1.3 GR18, GR23). The first
*> three characters are the line and the last three the column (§2002:9.2.5). The item is in line 2 and column 3 of its
*> record, so a record that starts in line L and column C has it in line L + 1 and column C + 2 (§2002:14.8.1.3 GR15). A
*> phrase that is not written gives line 1 or column 1 (GR16, GR17).
*> ABS of the item that holds -3 is 3 and ABS of -4 is 4: line 4, column 6. ABS without the word FUNCTION, which the
*> REPOSITORY paragraph permits (§2002:8.4.2.2.2 SR2), in the LINE phrase alone: line 4, column 3. The user-defined
*> function returns 7, in the COLUMN phrase alone: line 2, column 9. A compiler that takes no function-identifier in a
*> phrase does not translate the program, and one that uses the number of the argument gives another position.
*> The later texts have the same rules: §2014:8.4.2.2.2 SR12, §2014:14.9.1.2 SR5, §2023:8.4.3.2.3 SR12,
*> §2023:14.9.1.3 SR5.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
FUNCTION-ID. SLGSEVEN.
DATA DIVISION.
LINKAGE SECTION.
01  RES PIC 9(2).
PROCEDURE DIVISION RETURNING RES.
    MOVE 7 TO RES
    GOBACK.
END FUNCTION SLGSEVEN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGAFN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
REPOSITORY.
    FUNCTION SLGSEVEN
    FUNCTION ABS INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S9 VALUE -3.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-T PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT LINE FUNCTION ABS (WS-N) COLUMN FUNCTION ABS (-4) END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ABS IN BOTH PHRASES=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT LINE ABS (WS-N) END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ABS WITHOUT THE WORD FUNCTION=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT COLUMN SLGSEVEN END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "A USER-DEFINED FUNCTION=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    STOP RUN.
END PROGRAM SLGAFN.
