*>--- conformance-case
*> id: linkage-items-of-the-operands-control
*> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1249-linkage-redefines-of-non-formal, pb1249-linkage-condition-name-not-referenceable and
*> pb1249-linkage-index-name-not-referenceable: §2023:13.7.3 SR4 a), c) and e). L-A and L-T are operands of the header,
*> L-AR redefines L-A, L-A-ON is a condition-name of L-A, and L-IX is the index-name of a table in L-T.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31LKM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) VALUE "ABCD".
01 T PIC X(3) VALUE "XYZ".
PROCEDURE DIVISION.
MAIN-P.
    CALL "P31LKC" USING A T
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31LKC.
DATA DIVISION.
LINKAGE SECTION.
01 L-A PIC X(4).
    88 L-A-ON VALUE "ABCD".
01 L-AR REDEFINES L-A.
    05 L-AR1 PIC X(2).
    05 FILLER PIC X(2).
01 L-T.
    05 L-TE PIC X OCCURS 3 INDEXED BY L-IX.
PROCEDURE DIVISION USING L-A L-T.
SUB-P.
    DISPLAY L-AR
    DISPLAY L-AR1
    IF L-A-ON
        DISPLAY "ON"
    ELSE
        DISPLAY "OFF"
    END-IF
    SET L-IX TO 2
    DISPLAY L-TE (L-IX)
    EXIT PROGRAM.
END PROGRAM P31LKC.
END PROGRAM P31LKM.
