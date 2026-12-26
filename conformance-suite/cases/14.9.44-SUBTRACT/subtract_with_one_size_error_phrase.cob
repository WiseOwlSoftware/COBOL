*>--- conformance-case
*> id: subtract_with_one_size_error_phrase
*> rules: [2002-FMT-14.8.40.1, 2014-FMT-14.9.40.1, FMT-14.9.44.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.44.2 (§2014:14.9.40.1, §2002:14.8.40.1): in each format ON SIZE ERROR and NOT ON SIZE ERROR stand
*> within choice indicators in brackets: "zero or more of the alternatives contained within the choice indicators
*> shall be specified" (§2023:5.2.6.4), so either phrase may be written without the other.
*> Format 2 (GIVING) with ON SIZE ERROR alone: 5 - 1 = 4 is stored and the phrase is not executed; 8 - 99 = -91
*> does not fit one digit and the phrase is executed. Format 2 with NOT ON SIZE ERROR alone: 9 - 2 = 7 is stored
*> and the phrase is executed. Format 3 (CORRESPONDING) with each phrase alone: 9 - 3 = 6, then 6 - 3 = 3.
*> A compiler that takes the two phrases only as a pair does not translate the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBONEPH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC S9 VALUE 0.
01 G1.
   05 N PIC S9 VALUE 3.
01 G2.
   05 N PIC S9 VALUE 9.
01 E PIC -9.
PROCEDURE DIVISION.
M-P.
    SUBTRACT 1 FROM 5 GIVING S
        ON SIZE ERROR DISPLAY "WRONG"
    END-SUBTRACT
    MOVE S TO E
    DISPLAY "GIVING" E
    SUBTRACT 99 FROM 8 GIVING S
        ON SIZE ERROR DISPLAY "GIVING, SIZE ERROR"
    END-SUBTRACT
    SUBTRACT 2 FROM 9 GIVING S
        NOT ON SIZE ERROR DISPLAY "GIVING, NOT SIZE ERROR"
    END-SUBTRACT
    MOVE S TO E
    DISPLAY "GIVING" E
    SUBTRACT CORRESPONDING G1 FROM G2
        ON SIZE ERROR DISPLAY "WRONG"
    END-SUBTRACT
    MOVE N OF G2 TO E
    DISPLAY "CORRESPONDING" E
    SUBTRACT CORRESPONDING G1 FROM G2
        NOT ON SIZE ERROR DISPLAY "CORRESPONDING, NOT SIZE ERROR"
    END-SUBTRACT
    MOVE N OF G2 TO E
    DISPLAY "CORRESPONDING" E
    STOP RUN.
