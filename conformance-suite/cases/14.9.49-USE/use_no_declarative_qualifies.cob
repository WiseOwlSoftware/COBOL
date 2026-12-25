*>--- conformance-case
*> id: use_no_declarative_qualifies
*> rules: [GR-14.9.49.4-3, 2014-GR-14.9.45.3-3, 2002-GR-14.8.45.3-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.49.4 GR3 (§2014:14.9.45.3 GR3, §2002:14.8.45.3 GR3): the USE
*> statements of the source element are examined in order, and one that does
*> not match the exception condition is not selected. When none is selected,
*> and no containing source element has one with the GLOBAL attribute, no
*> declarative is executed.
*> INNER adds 5 to 95 in an item of two digits: the size error condition
*> raises EC-SIZE-OVERFLOW or EC-SIZE-TRUNCATION, and its own procedure for
*> EC-SIZE is executed, so checking is on and the procedure can be reached.
*> The UNSTRING statement has more characters than its receivers take:
*> EC-OVERFLOW-UNSTRING, not fatal. INNER has no procedure for it; the one of
*> OUTER, which contains INNER, has no GLOBAL phrase. Nothing is shown but the
*> line of the next statement.
*> Fails if the condition runs the procedure for EC-SIZE or that of OUTER.
>>TURN EC-SIZE EC-OVERFLOW CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. USENONE.
PROCEDURE DIVISION.
DECLARATIVES.
O-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-OVERFLOW.
O-P.
    DISPLAY "PROCEDURE OF OUTER".
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    CALL "USENONEI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. USENONEI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 99 VALUE 95.
01 S PIC X(8) VALUE "AB,CD,EF".
01 R1 PIC X(2).
01 R2 PIC X(2).
PROCEDURE DIVISION.
DECLARATIVES.
I-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
I-P.
    DISPLAY "PROCEDURE FOR EC-SIZE"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    ADD 5 TO N
    DISPLAY "AFTER ADD"
    UNSTRING S DELIMITED BY "," INTO R1 R2
    DISPLAY "AFTER UNSTRING " R1 " " R2
    EXIT PROGRAM.
END PROGRAM USENONEI.
END PROGRAM USENONE.
