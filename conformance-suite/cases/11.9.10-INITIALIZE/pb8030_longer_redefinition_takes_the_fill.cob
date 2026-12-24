*>--- conformance-case
*> id: pb8030_longer_redefinition_takes_the_fill
*> rules: [GR-11.9.10.4-2, GR-11.9.10.4-4, GR-14.6.2.3.2-L2.1,
*>    GR-13.18.44.4-1]
*> accept: {from: 2023}
*> requires: [A.3-15]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8030. §2023:14.6.2.3.2 GRL2.1: "the storage allocated for the implied or
*> associated sections is set to the specified-fill-character". §2023:13.18.44.3 SR8
*> lets the redefinition of a level-01 item be longer than that item, and
*> §2023:13.18.44.4 GR1 continues the shared area over all the bits the longer one
*> needs, so the storage it adds holds the fill too (Z is X"5A" in this program).
*> - WS, GROUP, BINARY, BITS, LS: the object of each shape without a VALUE clause, or
*>   with one of its own bits only.
*> - VALUE: the VALUE clause of the object (step 2) replaces the fill in its own
*>   characters only.
*> - ADDRESS: the same area when a data-address identifier takes the item's address.
*> - NATIONAL: every character position of the area holds the one fill.
*> - The called programs lay the fill again on each activation that puts them into the
*>   initial state: the first one, the one after CANCEL and each one of an INITIAL
*>   program; local-storage takes it on every activation. A second CALL without CANCEL
*>   keeps what the first stored.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8030A.
OPTIONS.
    INITIALIZE ALL TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2).
01 B REDEFINES A PIC X(5).
01 V PIC X(2) VALUE "cc".
01 W REDEFINES V PIC X(5).
01 GV VALUE "abc".
   05 GV1 PIC X.
   05 GV2 PIC XX.
01 GVR REDEFINES GV PIC X(6).
01 G1 PIC X(2).
01 G2 REDEFINES G1.
   05 FILLER PIC X(8).
   05 T PIC X(3).
01 C1 PIC X(1).
01 C2 REDEFINES C1.
   05 FILLER PIC X.
   05 CC PIC S9(4) BINARY.
   05 CD PIC X(2).
01 CX REDEFINES C1 PIC X(5).
01 BT PIC 1(3) USAGE BIT VALUE B"101".
01 BTR REDEFINES BT PIC X(3).
01 N1 PIC N(1).
01 N2 REDEFINES N1 PIC N(3).
01 AD PIC X(2).
01 ADR REDEFINES AD PIC X(5).
01 PP USAGE POINTER.
LOCAL-STORAGE SECTION.
01 L PIC X(2).
01 M REDEFINES L PIC X(5).
PROCEDURE DIVISION.
    SET PP TO ADDRESS OF AD.
    DISPLAY "WS=[" B "]".
    DISPLAY "VALUE=[" W "] [" GVR "]".
    DISPLAY "GROUP=[" T "]".
    DISPLAY "BINARY=[" CX "]".
    DISPLAY "BITS=[" BTR(2:) "]".
    IF N2(2:1) = N2(1:1) AND N2(3:1) = N2(1:1) DISPLAY "NATIONAL".
    DISPLAY "ADDRESS=[" ADR "]".
    DISPLAY "LS=[" M "]".
    CALL "PB8030AS". CALL "PB8030AS". CANCEL "PB8030AS". CALL "PB8030AS".
    CALL "PB8030AI". CALL "PB8030AI".
    STOP RUN.
END PROGRAM PB8030A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8030AS.
OPTIONS.
    INITIALIZE ALL TO HIGH-VALUES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2).
01 B REDEFINES A PIC X(5).
01 AD PIC X(2) VALUE "xy".
01 ADR REDEFINES AD PIC X(5).
01 PP USAGE POINTER.
LOCAL-STORAGE SECTION.
01 L PIC X(2).
01 M REDEFINES L PIC X(5).
PROCEDURE DIVISION.
    SET PP TO ADDRESS OF AD.
    IF B = HIGH-VALUES DISPLAY "B HIGH" ELSE DISPLAY "B [" B "]".
    IF ADR(1:2) = "xy" AND ADR(3:) = HIGH-VALUES DISPLAY "ADR HIGH"
    ELSE DISPLAY "ADR [" ADR "]".
    IF M = HIGH-VALUES DISPLAY "M HIGH" ELSE DISPLAY "M [" M "]".
    MOVE "12345" TO B ADR M.
END PROGRAM PB8030AS.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8030AI INITIAL.
OPTIONS.
    INITIALIZE WORKING-STORAGE TO X"71".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2).
01 B REDEFINES A PIC X(5).
PROCEDURE DIVISION.
    DISPLAY "INITIAL [" B "]".
    MOVE "12345" TO B.
END PROGRAM PB8030AI.
