*>--- conformance-case
*> id: pb7863_constant_length_of_capacity_register
*> rules: [GR-13.18.38.4-15, 2014-GR-13.18.38.3-15]
*> accept: {from: 2014}
*> portable: unverified
*> requires: [A.3-16, A.4.4]
*> source-format: free
*>---
*> The CAPACITY phrase: "Data-name-3 defines a numeric data item that contains the current capacity of the associated table"
*> (§2023:13.18.38.4 GR15; §2014:13.18.38.3 GR15). A constant entry's LENGTH OF and
*> BYTE-LENGTH OF take a data-name (§2023:13.10.2; §2014:13.10.1) and give the value of the LENGTH and BYTE-LENGTH functions
*> (§2023:13.10.4 GR5, GR6), so the constant equals FUNCTION LENGTH of the same data-name, wherever the table is described.
*> NOT PORTABLE: the size of data-name-3 is the implementor's; WiseOwl COBOL's is an unsigned 4-byte integer.
*> WHY IT CAN FAIL, leg by leg: AFTER and BYTES, the table stands after or before the constant and the name is not found;
*> DEMAND, a PICTURE needs the constant before the table is described; OWN, the table's own FROM phrase uses the constant;
*> TYPED, the register is supplied by a TYPE clause and only the qualifier tells the two apart; FILLER, the table has no name;
*> USAGE, the group's USAGE BINARY-DOUBLE applies to the table's elements and not to data-name-3 (8 would be printed);
*> GLOBAL, the table is the containing program's.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7863R.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K-AFTER CONSTANT AS LENGTH OF CAP-T.
01 R.
   05 A PIC X(K-DEMAND).
   05 D PIC X OCCURS DYNAMIC CAPACITY IN CAP-D FROM 2 TO 9.
01 K-DEMAND CONSTANT AS LENGTH OF CAP-D OF R.
01 T GLOBAL.
   05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP-T FROM 2 TO 9.
01 K-BYTES CONSTANT AS BYTE-LENGTH OF CAP-T OF T.
01 O.
   05 S PIC X OCCURS DYNAMIC CAPACITY IN CAP-O FROM K-OWN TO 9.
01 K-OWN CONSTANT AS LENGTH OF CAP-O.
01 TT TYPEDEF.
   05 C PIC X(3) OCCURS DYNAMIC CAPACITY IN CAP-C FROM 1 TO 3.
01 V TYPE TT.
01 W TYPE TT.
01 K-TYPED CONSTANT AS LENGTH OF CAP-C OF W.
01 F.
   05 FILLER PIC X OCCURS DYNAMIC CAPACITY IN CAP-F FROM 1 TO 3.
01 K-FILLER CONSTANT AS LENGTH OF CAP-F.
01 U USAGE BINARY-DOUBLE.
   05 L OCCURS DYNAMIC CAPACITY IN CAP-U FROM 1 TO 3.
01 K-USAGE CONSTANT AS LENGTH OF CAP-U.
01 N PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE K-AFTER TO N DISPLAY "AFTER " N
    MOVE FUNCTION LENGTH(CAP-T) TO N DISPLAY "FUNCTION " N
    MOVE K-BYTES TO N DISPLAY "BYTES " N
    MOVE FUNCTION LENGTH(A) TO N DISPLAY "DEMAND " N
    MOVE CAP-O TO N DISPLAY "OWN " N
    MOVE K-TYPED TO N DISPLAY "TYPED " N
    MOVE K-FILLER TO N DISPLAY "FILLER " N
    MOVE K-USAGE TO N DISPLAY "USAGE " N
    CALL "PB7863I"
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB7863I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC X(K-GLOBAL).
01 K-GLOBAL CONSTANT AS LENGTH OF CAP-T.
01 N PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(B) TO N DISPLAY "GLOBAL " N
    GOBACK.
END PROGRAM PB7863I.
END PROGRAM PB7863R.
