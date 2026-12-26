*>--- conformance-case
*> id: subtract_formats_with_both_phrases
*> rules: [2002-FMT-14.8.40.1, 2014-FMT-14.9.40.1, FMT-14.9.44.2, GR-14.9.44.4-2,
*>    2014-GR-14.9.40.3-2,
*>    2002-GR-14.8.40.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.44.2 (§2014:14.9.40.1, §2002:14.8.40.1): format 1 with several operands, literals and ROUNDED on
*> some of the receiving operands; format 2 with several operands before FROM, a literal after it and several
*> receiving operands; format 3 with CORR and ROUNDED. Each has both SIZE ERROR phrases, in one or the other
*> order, and END-SUBTRACT.
*> 10 less 1.5 and 1 is 7.5: 7 without ROUNDED, 8 with it. 9 less 1.5 and 1 is 6.5, 6 and 7. 5 less 1.5 is 3.5, 4
*> with ROUNDED. The fourth statement, format 2, stores -91, which needs two digits, in a receiving item of one digit;
*> it and the fifth, format 3, leave out the optional word ON: 4 less 1.5 is 2.5, stored as 2.
*> In the last statement identifier-2 is also the first item after GIVING: both items get the one result 6 - 1 = 5. A
*> compiler that subtracts again for the second item takes the 5 just stored and gives it 4.
*> A compiler that lacks a form does not translate the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBFWB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9V9 VALUE 1.5.
01 A PIC S99 VALUE 10.
01 B PIC S99 VALUE 10.
01 G1.
   05 N PIC 9V9 VALUE 1.5.
01 G2.
   05 N PIC S99 VALUE 5.
01 S PIC S9 VALUE 0.
01 E1 PIC Z9.
01 E2 PIC Z9.
PROCEDURE DIVISION.
M-P.
    SUBTRACT X 1 FROM A B ROUNDED
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "FROM"
    END-SUBTRACT
    PERFORM SHOW
    SUBTRACT X 1 FROM 9 GIVING A B ROUNDED
        NOT ON SIZE ERROR DISPLAY "GIVING"
        ON SIZE ERROR DISPLAY "SIZE ERROR"
    END-SUBTRACT
    PERFORM SHOW
    SUBTRACT CORR G1 FROM G2 ROUNDED
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "CORR"
    END-SUBTRACT
    MOVE N OF G2 TO A B
    PERFORM SHOW
    SUBTRACT 99 FROM 8 GIVING S
        SIZE ERROR DISPLAY "SIZE ERROR"
        NOT SIZE ERROR DISPLAY "STORED"
    END-SUBTRACT
    SUBTRACT CORR G1 FROM G2
        SIZE ERROR DISPLAY "SIZE ERROR"
        NOT SIZE ERROR DISPLAY "CORR"
    END-SUBTRACT
    MOVE N OF G2 TO A B
    PERFORM SHOW
    MOVE 6 TO A
    MOVE 0 TO B
    SUBTRACT 1 FROM A GIVING A B
    PERFORM SHOW
    STOP RUN.
SHOW.
    MOVE A TO E1
    MOVE B TO E2
    DISPLAY "  " E1 " " E2.
