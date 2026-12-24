*>--- conformance-case
*> id: pb8211_report_refmod_constant
*> rules: [SR-13.10.3-2, 2002-SR-13.9.2-2, 2014-SR-13.10.2-2, SR-13.18.16.3-1, 2002-SR-13.16.15.2-1]
*> accept: {from: 2002}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8211. "constant-name-1 may be used anywhere that a format specifies a literal of the class and category of
*> constant-name-1" (§2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2), and an integer-n of a format is an integer literal
*> (§2002:5.4, §2014:5.5, §2023:5.5).
*> The CONTROL clause takes an integer literal as leftmost-position and length of a reference-modified control (§2002:13.16.15.2,
*> §2014:13.18.16.2, §2023:13.18.16.3), and the operands of TYPE CONTROL FOOTING and RESET ON repeat the control. The major
*> control is the first two characters of KEY-ITEM, which change once, before the third GENERATE. PART accumulates over the minor
*> control and is reset with the major one: 1, then 1 + 2, then 4 after the reset; TOTAL is 3, then 4. The report file is read
*> back, and its record structure is defined by the implementor (§2002:13.3.4.3 GR4). Why it can fail: a constant-name bound is
*> refused as no integer literal, or the break is taken on the whole item, which changes at every GENERATE.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8211C.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C ARE 11 14 13.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8211c.dat".
    SELECT I-F ASSIGN TO "p8211c.dat".
DATA DIVISION.
FILE SECTION.
FD F REPORT IS RP.
FD I-F.
01 I-REC PIC X.
WORKING-STORAGE SECTION.
01 P-FROM CONSTANT AS 1.
01 P-LEN  CONSTANT AS 2.
01 KEY-ITEM PIC X(4) VALUE "AA01".
01 MINOR-C  PIC 9 VALUE 1.
01 AMOUNT   PIC 9 VALUE 1.
01 AT-END   PIC 9 VALUE 0.
01 I        PIC 99 VALUE 0.
01 A-LINE   PIC X(20) VALUE SPACES.
REPORT SECTION.
RD RP CONTROLS ARE KEY-ITEM(P-FROM:P-LEN) MINOR-C.
01 DT TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X(4) SOURCE KEY-ITEM.
01 TYPE CONTROL FOOTING MINOR-C LINE PLUS 1.
   05 COLUMN 1 PIC X(5) VALUE "PART".
   05 COLUMN 7 PIC 9 SUM AMOUNT RESET ON KEY-ITEM(P-FROM:P-LEN).
01 TYPE CONTROL FOOTING KEY-ITEM(P-FROM:P-LEN) LINE PLUS 1.
   05 COLUMN 1 PIC X(5) VALUE "TOTAL".
   05 COLUMN 7 PIC 9 SUM AMOUNT.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    INITIATE RP.
    GENERATE DT.
    MOVE "AA02" TO KEY-ITEM. MOVE 2 TO MINOR-C AMOUNT.
    GENERATE DT.
    MOVE "BB02" TO KEY-ITEM. MOVE 4 TO AMOUNT.
    GENERATE DT.
    TERMINATE RP.
    CLOSE F.
    OPEN INPUT I-F.
    PERFORM UNTIL AT-END = 1
        READ I-F AT END MOVE 1 TO AT-END
            NOT AT END PERFORM TAKE-BYTE
        END-READ
    END-PERFORM.
    PERFORM SHOW-LINE.
    CLOSE I-F.
    STOP RUN.
TAKE-BYTE.
    IF I-REC = SYM-X0A
        PERFORM SHOW-LINE
    ELSE
        IF I-REC NOT = SYM-X0D AND I-REC NOT = SYM-X0C
            ADD 1 TO I
            MOVE I-REC TO A-LINE(I:1)
        END-IF
    END-IF.
SHOW-LINE.
    IF A-LINE NOT = SPACES
        DISPLAY A-LINE(1:7) "|"
    END-IF.
    MOVE SPACES TO A-LINE.
    MOVE 0 TO I.
