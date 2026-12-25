*>--- conformance-case
*> id: scr-show-accept-initial-value-of-each-category
*> rules: [2002-GR-14.8.1.3-13, 2014-GR-14.9.1.3-13, GR-14.9.1.4-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-accept-initial-value-of-each-category.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR13: "For elementary screen items that have no FROM, USING, or VALUE clause, the initial value is as
*> if a MOVE statement were executed with the screen item as the receiving field. The sending item of the MOVE
*> statement is a figurative constant that depends on the category of the screen item as follows:" Its table gives
*> alphanumeric SPACES for an alphabetic, an alphanumeric and an alphanumeric-edited item, ZEROS for a boolean, a
*> numeric and a numeric-edited item, and national SPACES for a national and a national-edited item. The test
*> 2002-GR-14_8_1_3-13 shows an alphanumeric and a numeric item; this one shows the other categories.
*> The six input items have the TO clause alone, and their data items hold other values. The operator presses the enter
*> key and no other, so each item is transferred with its initial value (§2002:14.8.1.3 GR22): three spaces for the
*> alphabetic item, for the edited item of PICTURE XBX, for the national item and for the edited one of PICTURE NBN;
*> 000 for the boolean item; and 0 for the item of PICTURE ZZ9, whose content is transferred by FUNCTION NUMVAL-C.
*> A compiler that starts an item with the content of its data item, or does not transfer an item the operator did not
*> change, leaves the old value; one that starts a boolean or a numeric-edited item with spaces does not give zero.
*> The later texts have the same rule: §2014:14.9.1.3 GR13, §2023:14.9.1.4 GR13. The standard input holds the keys of
*> the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPINIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  D-A PIC A(3) VALUE "QQQ".
01  D-E PIC X(3) VALUE "???".
01  D-B PIC 1(3) VALUE B"111".
01  D-N PIC N(3) VALUE N"???".
01  D-M PIC N(3) VALUE N"???".
01  D-Z PIC 9(3) VALUE 777.
01  FLAGS.
    05  C1 PIC X(5) VALUE "NONE".
    05  C2 PIC X(5) VALUE "NONE".
    05  C3 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC A(3) TO D-A.
    05  LINE 2 COLUMN 1 PIC XBX TO D-E.
    05  LINE 3 COLUMN 1 PIC 1(3) TO D-B.
    05  LINE 4 COLUMN 1 PIC N(3) TO D-N.
    05  LINE 5 COLUMN 1 PIC NBN TO D-M.
    05  LINE 6 COLUMN 1 PIC ZZ9 TO D-Z.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    IF D-B = B"000"
        MOVE "SAME" TO C1
    ELSE
        MOVE "OTHER" TO C1
    END-IF
    IF D-N = N"   "
        MOVE "SAME" TO C2
    ELSE
        MOVE "OTHER" TO C2
    END-IF
    IF D-M = N"   "
        MOVE "SAME" TO C3
    ELSE
        MOVE "OTHER" TO C3
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHABETIC=" D-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED=" D-E "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BOOLEAN IS 000 " C1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL IS SPACES " C2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED IS SPACES " C3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED=" D-Z DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
