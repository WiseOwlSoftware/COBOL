*>--- conformance-case
*> id: 2002-DOC-B_1-65
*> rules: [2002-DOC-B.1-65]
*> accept: [2002]
*> source-format: free
*>---
*> ISO/IEC 1989:2002 13.16.22.3 rule 11 and DOC-A.1-85: an exclusion from restoring the
*> same internal representation is the filler bit, restored as zero. The zero with a negative
*> sign that MOVE -100 leaves in PIC S99 at 2002 is no exclusion: it is restored negative.
*> The filler bit is set to one and the sign to negative before the WRITE.
IDENTIFICATION DIVISION.
PROGRAM-ID. D2002B165.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "b165.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT BIT CHARACTER DATA.
01 F-REC.
    05 F-BITS.
       10 F-B1 PIC 1(3) USAGE BIT.
       10 F-B2 PIC 1(4) USAGE BIT.
    05 F-N PIC S99.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE HIGH-VALUE TO F-BITS(1:1).
    MOVE B"101" TO F-B1.
    MOVE B"0110" TO F-B2.
    MOVE -100 TO F-N.
    IF F-BITS = X"AD" DISPLAY "FILLER ONE BEFORE" END-IF.
    IF F-N(1:2) = "0}" DISPLAY "NEGATIVE ZERO BEFORE" END-IF.
    WRITE F-REC.
    CLOSE F.
    OPEN INPUT F.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF F-BITS = X"AC" DISPLAY "FILLER ZERO AFTER" ELSE DISPLAY "FILLER KEPT" END-IF.
    IF F-N(1:2) = "0{" DISPLAY "POSITIVE ZERO AFTER" END-IF.
    IF F-N(1:2) = "0}" DISPLAY "NEGATIVE ZERO AFTER" END-IF.
    CLOSE F.
    STOP RUN.
