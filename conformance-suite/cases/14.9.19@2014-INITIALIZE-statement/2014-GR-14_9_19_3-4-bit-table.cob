*>--- conformance-case
*> id: 2014-GR-14_9_19_3-4-bit-table
*> rules: [2014-GR-14.9.19.3-4, 2014-GR-14.6.8.5-p1, 2014-GR-8.5.1.5.3-p1]
*> accept: [2014]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8572. ISO 1989:2014, 14.9.19.3 GR4 (INITIALIZE statement): the effect is "as though a series of implicit MOVE or SET
*> statements, each of which has an elementary data item as its receiving operand, were executed", so INITIALIZE of
*> one element of a table of usage bit changes the bits of that element alone.
*> 8.5.1.5.3 puts the second element "at the next bit position in storage", inside a byte. 14.6.8.5: the value
*> goes to the boolean positions "with zero fill or truncation to the right".
*> 1  the second of two five-bit elements of a based record.
*> 2  the same with REPLACING, in a formal parameter that is a group passed by reference.
*> 3  the fourth of eight one-bit elements before a character item, in a record that redefines another.
IDENTIFICATION DIVISION.
PROGRAM-ID. INITB14A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G BASED.
   03 A PIC 1(5) USAGE BIT OCCURS 2.
01 W.
   03 B PIC 1(5) USAGE BIT OCCURS 2.
01 Q PIC X(4).
01 R REDEFINES Q.
   03 F PIC 1 USAGE BIT OCCURS 8.
   03 X PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    ALLOCATE G
    MOVE ALL B"1" TO A (1) A (2)
    INITIALIZE A (2)
    DISPLAY "1 " A (1) " " A (2)
    MOVE ALL B"1" TO B (1) B (2)
    CALL "INITB14B" USING W
    DISPLAY "2 " B (1) " " B (2)
    INITIALIZE R REPLACING BOOLEAN DATA BY B"0" ALPHANUMERIC DATA BY "AAA"
    INITIALIZE F (4) REPLACING BOOLEAN DATA BY B"1"
    DISPLAY "3 " F (1) F (2) F (3) F (4) F (5) F (6) F (7) F (8) " " X
    STOP RUN.
END PROGRAM INITB14A.
IDENTIFICATION DIVISION.
PROGRAM-ID. INITB14B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 2.
LINKAGE SECTION.
01 H.
   03 C PIC 1(5) USAGE BIT OCCURS 2.
PROCEDURE DIVISION USING H.
SUB-P.
    INITIALIZE C (K) REPLACING BOOLEAN DATA BY B"10"
    GOBACK.
END PROGRAM INITB14B.
