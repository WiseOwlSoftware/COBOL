*>--- conformance-case
*> id: pb8070_every_category
*> rules: [GR-14.9.36.4-3, GR-14.9.7.4-5, GR-12.4.6.3.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-22, A.4.3, A.4.5]
*> source-format: free
*> portable: unverified
*>---

*> §2023:14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state they were in
*> at the execution of the last COMMIT statement". §2023:12.4.6.3.3 SR7 excludes object references and SR10 based items, so an
*> item of every other category is saved and restored: a national dynamic-length item, a program-pointer, a pointer inside a strongly
*> typed group, an index data item, a table of dynamic-length items, and a floating-point item. Each is changed after the COMMIT. An
*> implementation that saves characters alone restores the pointers wrong or not at all, and one that saves a fixed image loses the
*> lengths 2, 1 and 3 of the COMMIT.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070EC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON ND PP ST IX T F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ND PIC N DYNAMIC LENGTH VALUE N"ab".
01 PP USAGE PROGRAM-POINTER.
01 STT TYPEDEF STRONG. 05 SP USAGE POINTER. 05 SN PIC 9 VALUE 1.
01 ST TYPE STT.
01 IX USAGE INDEX.
01 T. 05 TR OCCURS 2. 10 TD PIC X DYNAMIC LENGTH.
01 F USAGE FLOAT-SHORT.
01 X PIC X.
01 Y PIC X.
01 TB. 05 TE PIC X OCCURS 3 INDEXED BY I.
PROCEDURE DIVISION.
    SET PP TO NULL SET SP TO ADDRESS OF X
    MOVE "p" TO TD(1) MOVE "qrs" TO TD(2) MOVE 1.5 TO F
    SET I TO 2 SET IX TO I
    COMMIT
    MOVE N"longer" TO ND SET PP TO ENTRY "PB8070EC"
    SET SP TO ADDRESS OF Y MOVE 9 TO SN
    MOVE "longer" TO TD(1) MOVE "" TO TD(2) MOVE 7 TO F
    SET I TO 3 SET IX TO I
    ROLLBACK
    DISPLAY ND "."
    IF PP = NULL DISPLAY "PP" END-IF
    IF SP = ADDRESS OF X DISPLAY "SP" SN END-IF
    SET I TO IX IF I = 2 DISPLAY "IX" END-IF
    DISPLAY TD(1) TD(2)
    IF F = 1.5 DISPLAY "F" END-IF
    STOP RUN.
