*>--- conformance-case
*> id: scr-legal-to-an-item-that-only-receives
*> rules: [2002-SR-13.16.54.2-1, 2014-SR-13.18.56.2-1, SR-13.18.56.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-to-an-item-that-only-receives.in
*> source-format: free
*>---
*> §2002:13.16.54.2 SR1: "The category of identifier-1 shall be a permissible category as a receiving operand in a
*> MOVE statement where the sending operand has the same PICTURE clause as the subject of the entry." The rule speaks
*> of one direction, that of the transfer. Table 17 of §2002:14.8.24.2 allows a move of an alphabetic and of an
*> alphanumeric item to a national one, and refuses each in the other direction. The TO clauses of an alphabetic and
*> of an alphanumeric screen item name a national item; each gets the key data as a MOVE gives it (§2002:14.8.1.3
*> GR22c). A compiler that asks for a move in both directions does not translate the program.
*> The later texts have the same rule: §2014:13.18.56.2 SR1, §2023:13.18.56.3 SR1.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY004.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC N(3) VALUE N"???".
01  WS-X PIC N(3) VALUE N"???".
01  R1 PIC X(5) VALUE "NONE".
01  R2 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC A(3) TO WS-A AUTO.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-X.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    IF WS-A = N"ABC"
        MOVE "SAME" TO R1
    ELSE
        MOVE "OTHER" TO R1
    END-IF
    IF WS-X = N"D5 "
        MOVE "SAME" TO R2
    ELSE
        MOVE "OTHER" TO R2
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHABETIC TO NATIONAL, ABC=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC TO NATIONAL, D5 AND A SPACE=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
