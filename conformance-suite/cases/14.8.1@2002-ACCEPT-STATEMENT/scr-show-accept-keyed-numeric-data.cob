*>--- conformance-case
*> id: scr-show-accept-keyed-numeric-data
*> rules: [2002-GR-14.8.1.3-22, 2014-GR-14.9.1.3-22, GR-14.9.1.4-22, 2002-GR-14.8.1.3-20, 2014-GR-14.9.1.3-20,
*>    GR-14.9.1.4-20]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-accept-keyed-numeric-data.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.3 GR20: "If the screen item is numeric, the entered data shall be acceptable as an argument to the
*> NUMVAL function. If the screen item is numeric-edited, the entered data shall be acceptable as an argument to the
*> NUMVAL-C function." §2002:14.8.1.3 GR22 a) and b): a numeric item is transferred as though by COMPUTE
*> receiving-field = FUNCTION NUMVAL (screen-item), a numeric-edited one by FUNCTION NUMVAL-C (screen-item).
*> Three ACCEPT statements, each of one item, each ended by the enter key. The operator keys as many characters as the
*> item has character positions, so the item holds exactly the keys whether a key replaces a character or is put before
*> it. Into the item of PICTURE 9(3)V99 the keys 012.5: a written decimal point, which the PICTURE does not have;
*> NUMVAL gives 12.5 and the receiving item of 9(3)V99 holds 012.50. Into the item of PICTURE S9(3) the keys -03: a
*> written sign; NUMVAL gives -3. Into the numeric-edited item of PICTURE $Z,ZZ9.99 the keys $12.5 and four spaces: a
*> currency sign, and digits that do not stand at the positions the PICTURE gives them; NUMVAL-C gives 12.5.
*> A compiler that moves the keyed characters to the receiving item as digits, takes the PICTURE's assumed decimal
*> point for the keyed one, or de-edits the keys by the positions of the PICTURE gives other values; one that reads the
*> numeric-edited item by NUMVAL does not accept the currency sign.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:14.9.1.3 GR20 and GR22, §2023:14.9.1.4 GR20 and GR22.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWNUMKY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N1 PIC 9(3)V99 VALUE 7.
01  WS-N2 PIC S9(3) VALUE 7.
01  WS-N3 PIC 9(4)V99 VALUE 7.
01  WS-E1 PIC 999.99.
01  WS-E2 PIC -999.
01  WS-E3 PIC 9999.99.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(3)V99 TO WS-N1.
01  S2.
    05  LINE 1 COLUMN 1 PIC S9(3) TO WS-N2.
01  S3.
    05  LINE 1 COLUMN 1 PIC $Z,ZZ9.99 TO WS-N3.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    ACCEPT S3 END-ACCEPT
    MOVE WS-N1 TO WS-E1
    MOVE WS-N2 TO WS-E2
    MOVE WS-N3 TO WS-E3
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED DECIMAL POINT=" WS-E1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED SIGN=" WS-E2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED CURRENCY SIGN=" WS-E3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
