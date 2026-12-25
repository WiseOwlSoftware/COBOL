*>--- conformance-case
*> id: pb8032_edited_items_without_value
*> rules: [GR-13.18.15.4-1, GR-8.5.1.9.5-p1, GR-14.9.20.4-6,
*>    2014-GR-13.18.15.3-1, 2014-GR-8.5.1.6.3.4-p1, 2014-GR-14.9.19.3-6, GR-13.18.40.4-7]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> kb/Work PB8032. A constant record (§2023:13.18.15.4 GR1; §2014:13.18.15.3 GR1) and an
*> element created in an INITIALIZED table (§2023:8.5.1.9.5; §2014:8.5.1.6.3.4) hold what
*> INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO DEFAULT gives. Its default for an
*> alphanumeric-edited and a national-edited item is SPACES (§2023:14.9.20.4 GR6c) as
*> the sender of an implicit MOVE (GR4), and a MOVE to an edited item edits: the
*> insertion characters /, 0 and B appear. INIT shows the INITIALIZE statement itself.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8032A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A.
   05 A1 PIC XX/XX.
01 C CONSTANT RECORD.
   05 C1 PIC XX/XX.
   05 C2 PIC XX0XX.
   05 C3 PIC AABAA.
   05 C4 PIC ZZ9.
   05 C5 PIC X/X OCCURS 2.
   05 FILLER PIC X/X.
01 CR.
   05 CR1 PIC X(27).
01 N CONSTANT RECORD.
   05 N1 PIC NN/NN.
   05 N2 PIC NN0NN.
01 G.
   05 D OCCURS DYNAMIC FROM 1 TO 9 INITIALIZED.
      10 D1 PIC XX/XX.
      10 D2 PIC 9.
01  N1-E PIC X(5).
01  N2-E PIC X(5).
LOCAL-STORAGE SECTION.
01 L CONSTANT RECORD.
   05 L1 PIC XX/XX.
PROCEDURE DIVISION.
    INITIALIZE A.
    DISPLAY "INIT=[" A1 "]".
    DISPLAY "CONSTANT=[" C1 "][" C2 "][" C3 "][" C4 "][" C5(2) "]".
    MOVE C TO CR.
    DISPLAY "RECORD=[" CR1 "]".
    IF N1 = N"  /"
        MOVE "  /" TO N1-E
    ELSE
        MOVE ALL "?" TO N1-E
    END-IF
    IF N2 = N"  0"
        MOVE "  0" TO N2-E
    ELSE
        MOVE ALL "?" TO N2-E
    END-IF
    DISPLAY "NATIONAL=[" N1-E "][" N2-E "]".
    MOVE 5 TO D2(3).
    DISPLAY "NEW=[" D1(2) "]".
    DISPLAY "LOCAL=[" L1 "]".
    STOP RUN.
