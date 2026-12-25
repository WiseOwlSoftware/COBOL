*>--- conformance-case
*> id: pb8031_initialized_table_opening_replaces_fill
*> rules: [GR-11.9.10.4-4, GR-11.9.10.4-2, GR-14.6.2.3.2-L2.6,
*>    GR-14.6.2.3.2-p3]
*> accept: {from: 2023}
*> requires: [A.4.4]
*> source-format: free
*>---
*> kb/Work PB8031. §2023:14.6.2.3.2 orders its steps: 1) sets the storage to the
*> specified-fill-character, and 6) sets each capacity to its minimum and, with
*> INITIALIZED, "all the occurrences, if any, of the table are then initialized". The
*> occurrences D, K and L open with hold the defaults; M, without INITIALIZED, the fill.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8031B.
OPTIONS.
    INITIALIZE ALL TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 D PIC X(2) OCCURS DYNAMIC FROM 2 TO 9 INITIALIZED.
01 H.
   05 K PIC 9(3) OCCURS DYNAMIC FROM 1 TO 9 INITIALIZED.
01 I.
   05 M PIC X(3) OCCURS DYNAMIC FROM 1 TO 9.
LOCAL-STORAGE SECTION.
01 J.
   05 L PIC X(2) OCCURS DYNAMIC FROM 1 TO 9 INITIALIZED.
PROCEDURE DIVISION.
    DISPLAY "D=[" D(1) "][" D(2) "]".
    IF K(1) IS NUMERIC AND K(1) = 0 DISPLAY "K=0"
    ELSE DISPLAY "K NOT ZERO".
    IF M(1) = ALL X"5A" DISPLAY "M FILLED"
    ELSE DISPLAY "M NOT FILLED" END-IF.
    DISPLAY "L=[" L(1) "]".
    STOP RUN.
