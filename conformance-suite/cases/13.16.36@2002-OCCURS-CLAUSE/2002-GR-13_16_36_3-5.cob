*>--- conformance-case
*> id: 2002-GR-13_16_36_3-5
*> rules: [2002-GR-13.16.36.3-5, 2014-GR-13.18.38.3-5, GR-13.18.38.4-5,
*>    2002-SR-8.4.1.2.2-5, SR-8.4.2.3.3-5, 2014-FMT-8.4.1.1.1,
*>    FMT-8.4.2.2.2, 2014-SR-8.4.1.2.2-5]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.36.3 GR5: "During a DISPLAY screen or an ACCEPT screen statement that references a screen item whose
*> description includes the OCCURS clause and whose description or whose subordinate's description includes a FROM, TO,
*> or USING clause, the data values for corresponding table elements are moved from the data table element to the screen
*> table element or from the screen table element to the data table element." The FROM item of the screen table is a
*> table of three numeric elements. The first DISPLAY moves three valid ones. For the second the third element holds XX.
*> §2002:14.5.12.2 GR1: "the content of that sending operand would evaluate to false in a boolean or numeric class
*> condition, respectively, the result of the reference is undefined and an EC-DATA-INCOMPATIBLE exception condition is
*> set to exist". The declarative for the condition runs, which shows that the third element is moved. A compiler that
*> moves the first element to each occurrence prints the last line of the program instead.
*> The later texts have the same rule: §2014:13.18.38.3 GR5, §2023:13.18.38.4 GR5.
>>TURN EC-SCREEN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OCCINC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-X PIC X(6) VALUE "112233".
01  WS-T REDEFINES WS-X.
    05  TE PIC 9(2) OCCURS 3 TIMES.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  OCCURS 3 TIMES COLUMN PLUS 1 PIC 9(2) FROM TE.
PROCEDURE DIVISION.
DECLARATIVES.
D-SECT SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D-PARA.
    MOVE SPACES TO RESULT-LINE
    STRING "THREE VALID ELEMENTS " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THIRD ELEMENT INVALID " FUNCTION EXCEPTION-STATUS DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END DECLARATIVES.
MAIN-SECT SECTION.
MAIN-PARA.
    DISPLAY S1
    MOVE "OK" TO R1
    MOVE "1122XX" TO WS-X
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "THE THIRD ELEMENT WAS NOT MOVED"
    STOP RUN.
