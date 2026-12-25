*>--- conformance-case
*> id: scr-show-accept-transfer-size-error
*> rules: [2002-GR-14.8.1.3-22, 2014-GR-14.9.1.3-22, GR-14.9.1.4-22, 2002-GR-14.6.4-L3.3, 2014-GR-14.7.4-L3.4,
*>    GR-14.7.5-L3.4]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.12]
*> stdin: scr-show-accept-transfer-size-error.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.3 GR22 a: "If the screen item is numeric, the data is transferred as though the following statement
*> were executed: COMPUTE receiving-field = FUNCTION NUMVAL (screen-item)". That COMPUTE has no SIZE ERROR phrase, so
*> §2002:14.6.4 applies to it: "if the absolute value of the result of an arithmetic statement exceeds the largest
*> value that may be contained in the associated resultant data item, the EC-SIZE-TRUNCATION exception condition is
*> set to exist" and "processing proceeds as specified in 14.5.12.1.2, Fatal exception conditions". The checking of
*> the exception is on, and a declarative for it resumes at the statement after the ACCEPT.
*> Two ACCEPT statements, each of one numeric field of five digits in which the operator keys 12345 and the enter
*> key. S2: the receiving item has five digits, the value is stored, no condition exists and NOT ON EXCEPTION is
*> executed. S1: the receiving item has three digits and holds 7. The value 12345 exceeds 999, so the condition
*> exists: the declarative is executed, FUNCTION EXCEPTION-STATUS giving the condition's name, and the receiving item
*> still holds 7. Neither phrase of that ACCEPT is executed: the statement has no successful completion (GR24), and
*> ON EXCEPTION is for an unsuccessful completion, a function key and an EC-SCREEN exception condition (GR25).
*> A compiler that stores 345 and goes on, or that takes the size error for an exception of the ACCEPT's phrases,
*> fails. The standard input holds the keys of the operator; a line end is the enter key. Each field is filled whole,
*> so the keys give the same content whether a key replaces a character or is inserted.
*> The later texts have the same rules: §2014:14.9.1.3 GR22 and §2014:14.7.4, §2023:14.9.1.4 GR22 and §2023:14.7.5
*> ("if the result of the arithmetic statement is a value further from zero than permitted for the associated
*> resultant data item").
>>TURN EC-SIZE-TRUNCATION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWACSZE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-FITS PIC 9(5) VALUE 8.
01  WS-N PIC 9(3) VALUE 7.
01  EC-1 PIC X(31) VALUE SPACES.
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(5) TO WS-N.
01  S2.
    05  LINE 1 COLUMN 1 PIC 9(5) TO WS-FITS.
PROCEDURE DIVISION.
DECLARATIVES.
SIZE-ERRORS SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
SIZE-ERRORS-PARA.
    MOVE FUNCTION EXCEPTION-STATUS TO EC-1
    RESUME NEXT STATEMENT.
END DECLARATIVES.
MAIN-PART SECTION.
MAIN-PARA.
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "A VALUE THE ITEM HOLDS " R2 " " WS-FITS DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "A VALUE THE ITEM CANNOT HOLD " R1 " " WS-N DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    STOP RUN.
