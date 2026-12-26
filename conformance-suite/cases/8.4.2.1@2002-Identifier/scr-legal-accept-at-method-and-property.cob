*>--- conformance-case
*> id: scr-legal-accept-at-method-and-property
*> rules: [2002-FMT-8.4.2.1.1, 2014-FMT-8.4.2.1.1, FMT-8.4.3.1.2, 2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5,
*>    SR-14.9.1.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-accept-at-method-and-property.in
*> source-format: free
*>---
*> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be unsigned integer data items." An identifier may be an
*> inline method invocation (§2002:8.4.2.1.1, format 4) and an object property (format 7). Each references an item with
*> the description of the RETURNING item of its method (§2002:8.4.2.4.3 GR1 b, §2002:8.4.2.9.3 GR1), here PIC 9(2).
*> The position of the input item is read from the cursor locator: the enter key ends the ACCEPT with no other key, so
*> the cursor is where the statement puts it, at the start of the input item (§2002:14.8.1.3 GR18, GR23). The first
*> three characters are the line and the last three the column (§2002:9.2.5). The item is in line 2 and column 3 of its
*> record, so a record that starts in line L and column C has it in line L + 1 and column C + 2 (§2002:14.8.1.3 GR15). A
*> phrase that is not written gives line 1 or column 1 (GR16, GR17).
*> The method returns 5 and the property is 6. The method in the LINE phrase and the property in the COLUMN phrase:
*> line 6, column 8. The method in the COLUMN phrase alone: line 2, column 7. The property in the LINE phrase alone:
*> line 7, column 3. A compiler that lacks one of the two formats in a phrase does not translate the program.
*> The later texts have the same formats and the same rule: §2014:8.4.2.1.1, §2014:14.9.1.2 SR5, §2023:8.4.3.1.2,
*> §2023:14.9.1.3 SR5.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
CLASS-ID. SLGPLACE.
IDENTIFICATION DIVISION.
FACTORY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  PLACE-COLUMN PIC 9(2) VALUE 6 PROPERTY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. THE-LINE.
DATA DIVISION.
LINKAGE SECTION.
01  RES PIC 9(2).
PROCEDURE DIVISION RETURNING RES.
    MOVE 5 TO RES
    GOBACK.
END METHOD THE-LINE.
END FACTORY.
END CLASS SLGPLACE.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGAOO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
REPOSITORY.
    CLASS SLGPLACE
    PROPERTY PLACE-COLUMN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-T PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT LINE SLGPLACE :: "THE-LINE" COLUMN PLACE-COLUMN OF SLGPLACE END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "METHOD, PROPERTY=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT COLUMN SLGPLACE :: "THE-LINE" END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "METHOD AS THE COLUMN=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT LINE PLACE-COLUMN OF SLGPLACE END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "PROPERTY AS THE LINE=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    STOP RUN.
END PROGRAM SLGAOO.
