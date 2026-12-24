*>--- conformance-case
*> id: pb8031_initialized_table_opening_occurrences
*> rules: [GR-14.6.2.3.2-L2.6, GR-8.5.1.9.5-p1, GR-14.9.20.4-10,
*>    2014-GR-14.6.2.1.2.1-L2.5, 2014-GR-8.5.1.6.3.4-p1,
*>    2014-GR-14.9.19.3-9]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> kb/Work PB8031. §2023:14.6.2.3.2 GRL2.6 (§2014:14.6.2.1.2.1 GRL2.5): the capacity is set to
*> the minimum, and "If the INITIALIZED keyword is present in the OCCURS clause, all the
*> occurrences, if any, of the table are then initialized". The phrase initializes as
*> INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO DEFAULT does (§2023:8.5.1.9.5;
*> §2014:8.5.1.6.3.4), so an occurrence the table opens with holds what one created later
*> holds:
*> - a numeric-edited item zero, edited; an alphanumeric-edited and a national-edited
*>   item spaces, edited (§2023:14.9.20.4 GR6c);
*> - an item under a group VALUE clause its own default, because the sender is the VALUE
*>   clause of the elementary item (§2023:14.9.20.4 GR5c.1.b);
*> - an item with a VALUE clause that value, and one with a table VALUE its occurrence's;
*> - a dynamic-capacity table inside the occurrence initialized occurrences, whether or
*>   not it says INITIALIZED (§2023:14.9.20.4 GR10; §2014:14.9.19.3 GR9).
*> R and S are one description; the address of S is taken. The called program opens its
*> tables on its first CALL, after CANCEL, and (local-storage) on every CALL.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8031A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 D PIC ZZ9 OCCURS DYNAMIC FROM 2 TO 9 INITIALIZED.
01 R.
   05 RO OCCURS DYNAMIC FROM 1 TO 9 INITIALIZED.
      10 RI PIC ZZ9 OCCURS DYNAMIC FROM 1 TO 9.
      10 RN PIC NN/NN.
      10 RA PIC XX/XX.
      10 RG VALUE "gv".
         15 RG1 PIC XX.
      10 RV PIC X(2) VALUE "vv".
01 S.
   05 SO OCCURS DYNAMIC FROM 1 TO 9 INITIALIZED.
      10 SI PIC ZZ9 OCCURS DYNAMIC FROM 1 TO 9.
      10 SN PIC NN/NN.
      10 SA PIC XX/XX.
      10 SG VALUE "gv".
         15 SG1 PIC XX.
      10 SV PIC X(2) VALUE "vv".
01 T.
   05 TT OCCURS DYNAMIC FROM 3 TO 9 INITIALIZED.
      10 TV PIC ZZ9 VALUES "  7" "  8" FROM (1) TO (2).
01 P USAGE POINTER.
PROCEDURE DIVISION.
    SET P TO ADDRESS OF S.
    DISPLAY "D  [" D(1) "][" D(2) "]".
    DISPLAY "R1 [" RI(1 1) "][" RA(1) "][" RG1(1) "][" RV(1) "]".
    DISPLAY "S1 [" SI(1 1) "][" SA(1) "][" SG1(1) "][" SV(1) "]".
    DISPLAY "T  [" TV(1) "][" TV(2) "][" TV(3) "]".
    IF RN(1) = N"  /  " AND SN(1) = N"  /  " DISPLAY "NATIONAL 1".
    MOVE 5 TO RI(3 2) SI(3 2).
    DISPLAY "R2 [" RI(2 1) "][" RA(2) "][" RG1(2) "][" RV(2) "]".
    DISPLAY "S2 [" SI(2 1) "][" SA(2) "][" SG1(2) "][" SV(2) "]".
    IF RN(2) = N"  /  " AND SN(2) = N"  /  " DISPLAY "NATIONAL 2".
    DISPLAY "R3 [" RI(3 1) "][" RI(3 2) "] S3 [" SI(3 1) "][" SI(3 2) "]".
    CALL "PB8031AS". CALL "PB8031AS". CANCEL "PB8031AS". CALL "PB8031AS".
    STOP RUN.
END PROGRAM PB8031A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8031AS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 D OCCURS DYNAMIC FROM 2 TO 9 INITIALIZED.
      10 DA PIC XX/XX.
      10 DB PIC ZZ9 OCCURS 2.
LOCAL-STORAGE SECTION.
01 L.
   05 E PIC XX/XX OCCURS DYNAMIC FROM 1 TO 9 INITIALIZED.
PROCEDURE DIVISION.
    DISPLAY "WS [" DA(1) "][" DB(2 2) "] LS [" E(1) "]".
    MOVE "abcd" TO DA(1) E(1).
    MOVE 7 TO DB(2 2).
END PROGRAM PB8031AS.
