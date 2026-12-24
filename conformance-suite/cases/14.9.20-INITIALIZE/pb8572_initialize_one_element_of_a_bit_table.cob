*>--- conformance-case
*> id: pb8572_initialize_one_element_of_a_bit_table
*> rules: [GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.9.20.4-6,
*>    GR-8.5.1.6.3-p1, GR-14.6.8.6-p1, GR-13.18.1.4-2]
*> accept: {from: 2002}
*> requires: [A.3-23]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8572: INITIALIZE of one element of an elementary table of usage bit whose elements are not a whole
*> number of bytes long.
*>
*> ISO 14.9.20.4 GR4: the effect is "as though a series of implicit MOVE or SET statements, each of which has an
*> elementary data item as its receiving operand, were executed", so the bits of the element named change and no
*> others. ISO 8.5.1.6.3: a bit item that follows a bit item of the same level "is at the next bit position in
*> storage", so A (2) starts at the sixth bit of the byte A (1) starts. ISO 14.6.8.6: the value goes to the boolean
*> positions "with zero fill or truncation to the right". A compiler that steps the table by whole bytes changes
*> the last two bits of A (2) alone, and for F (4) it changes Y.
*>
*> A  A (2) with ZERO, A (2) by a data item with B"10", A (1) with ZERO, in a based record, an external one, a
*>    redefined one, a redefining one and a formal parameter.
*> F  the fourth of eight one-bit elements, before a character item.
*> M  an element of a table in a table; then an element of a national, a packed and an ALIGNED bit table behind it.
*>    13.18.1.4 GR2 gives each element of Z its own first bit of a byte.
*> D  a based record laid over the second element of a table, and a formal parameter whose argument is the third.
*> V  a table format VALUE: ALLOCATE INITIALIZED, then ALL TO VALUE of one element, whose sending operand is the
*>    literal "that corresponds to the occurrence being initialized" (GR6 a3). VA (4) has none and keeps its content.
*> S  an element found by SEARCH in a table that SORT has ordered.
*> G  an element of a table in a bit group that is itself an element, then the group, then MOVE CORRESPONDING to it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8572A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9.
01 KB PIC S9(4) USAGE COMP.
01 B BASED.
   03 A PIC 1(5) USAGE BIT OCCURS 2.
   03 X PIC X(3).
01 E EXTERNAL.
   03 A PIC 1(5) USAGE BIT OCCURS 2.
   03 X PIC X(3).
01 R.
   03 A PIC 1(5) USAGE BIT OCCURS 2.
   03 X PIC X(3).
01 RR REDEFINES R PIC X(5).
01 QQ PIC X(5).
01 Q REDEFINES QQ.
   03 A PIC 1(5) USAGE BIT OCCURS 2.
   03 X PIC X(3).
01 L.
   03 A PIC 1(5) USAGE BIT OCCURS 2.
   03 X PIC X(3).
01 F1 BASED.
   03 F PIC 1 USAGE BIT OCCURS 8.
   03 Y PIC X(3).
01 M EXTERNAL.
   03 T OCCURS 2.
      05 H PIC 1(3) USAGE BIT.
      05 C PIC 1(5) USAGE BIT OCCURS 3.
      05 N PIC N(2) OCCURS 2.
      05 P PIC 9(3) PACKED-DECIMAL OCCURS 2.
   03 Z PIC 1(3) USAGE BIT ALIGNED OCCURS 3.
01 W.
   03 WE OCCURS 3.
      05 WX PIC X.
      05 WA PIC 1(5) USAGE BIT OCCURS 2.
01 D BASED.
   03 DX PIC X.
   03 DA PIC 1(5) USAGE BIT OCCURS 2.
01 V BASED.
   03 VF PIC 1(3) USAGE BIT.
   03 VA PIC 1(5) USAGE BIT OCCURS 4
      VALUES ARE B"10101" B"01010" FROM (1) TO (3).
01 S EXTERNAL.
   03 SF PIC 1(3) USAGE BIT.
   03 ST OCCURS 3 INDEXED BY I.
      05 SA PIC 1(5) USAGE BIT OCCURS 2.
      05 SK PIC 9.
01 G BASED.
   03 GF PIC 1(3) USAGE BIT.
   03 GG GROUP-USAGE BIT OCCURS 3.
      05 GA PIC 1(2).
      05 GB PIC 1(3) OCCURS 2.
      05 GC PIC 1(3).
01 J GROUP-USAGE BIT.
   03 GC PIC 1(4) VALUE B"0101".
   03 GA PIC 1 VALUE B"0".
PROCEDURE DIVISION.
MAIN-P.
    ALLOCATE B ALLOCATE F1 ALLOCATE G
    MOVE 2 TO K MOVE 2 TO KB

    MOVE ALL B"1" TO A OF B (1) A OF B (2) MOVE "xyz" TO X OF B
    INITIALIZE A OF B (2)
    DISPLAY "A based " A OF B (1) " " A OF B (2) " " X OF B
    MOVE ALL B"1" TO A OF B (2)
    INITIALIZE A OF B (K) REPLACING BOOLEAN DATA BY B"10"
    DISPLAY "A based " A OF B (1) " " A OF B (2) " " X OF B
    INITIALIZE A OF B (1)
    DISPLAY "A based " A OF B (1) " " A OF B (2) " " X OF B

    MOVE ALL B"1" TO A OF E (1) A OF E (2) MOVE "xyz" TO X OF E
    INITIALIZE A OF E (2)
    DISPLAY "A external " A OF E (1) " " A OF E (2) " " X OF E
    MOVE ALL B"1" TO A OF E (2)
    INITIALIZE A OF E (KB) REPLACING BOOLEAN DATA BY B"10"
    DISPLAY "A external " A OF E (1) " " A OF E (2) " " X OF E
    INITIALIZE A OF E (1)
    DISPLAY "A external " A OF E (1) " " A OF E (2) " " X OF E

    MOVE ALL B"1" TO A OF R (1) A OF R (2) MOVE "xyz" TO X OF R
    INITIALIZE A OF R (2)
    DISPLAY "A redefined " A OF R (1) " " A OF R (2) " " X OF R
    MOVE ALL B"1" TO A OF R (2)
    INITIALIZE A OF R (K) REPLACING BOOLEAN DATA BY B"10"
    DISPLAY "A redefined " A OF R (1) " " A OF R (2) " " X OF R
    INITIALIZE A OF R (1)
    DISPLAY "A redefined " A OF R (1) " " A OF R (2) " " X OF R

    MOVE ALL B"1" TO A OF Q (1) A OF Q (2) MOVE "xyz" TO X OF Q
    INITIALIZE A OF Q (2)
    DISPLAY "A redefining " A OF Q (1) " " A OF Q (2) " " X OF Q
    MOVE ALL B"1" TO A OF Q (2)
    INITIALIZE A OF Q (KB) REPLACING BOOLEAN DATA BY B"10"
    DISPLAY "A redefining " A OF Q (1) " " A OF Q (2) " " X OF Q
    INITIALIZE A OF Q (1)
    DISPLAY "A redefining " A OF Q (1) " " A OF Q (2) " " X OF Q

    CALL "PB8572B" USING L
    DISPLAY "A argument " A OF L (1) " " A OF L (2) " " X OF L

    INITIALIZE F1 MOVE "AAA" TO Y
    INITIALIZE F (4) REPLACING BOOLEAN DATA BY B"1"
    DISPLAY "F " F (1) F (2) F (3) F (4) F (5) F (6) F (7) F (8) " " Y

    INITIALIZE M REPLACING BOOLEAN DATA BY B"11111"
       NATIONAL DATA BY N"nn" NUMERIC DATA BY 777
    INITIALIZE C (2 2)
    DISPLAY "M " H (1) " " C (1 1) " " C (1 2) " " C (1 3)
       " " H (2) " " C (2 1) " " C (2 2) " " C (2 3)
    INITIALIZE N (2 1) P (2 2) Z (2)
    DISPLAY "M " P (1 1) " " P (1 2) " " P (2 1) " " P (2 2)
       " " Z (1) " " Z (2) " " Z (3)
    IF N (1 2) = N"nn" AND N (2 1) = N"  " AND N (2 2) = N"nn"
       DISPLAY "M national"
    END-IF

    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
       MOVE "a" TO WX (K) MOVE ALL B"1" TO WA (K 1) WA (K 2)
    END-PERFORM
    SET ADDRESS OF D TO ADDRESS OF WE (2)
    INITIALIZE DA (2)
    CALL "PB8572C" USING WE (3)
    DISPLAY "D " WX (1) " " WA (1 1) " " WA (1 2)
       " " WX (2) " " WA (2 1) " " WA (2 2)
       " " WX (3) " " WA (3 1) " " WA (3 2)

    ALLOCATE V INITIALIZED
    DISPLAY "V " VF " " VA (1) " " VA (2) " " VA (3) " " VA (4)
    MOVE ALL B"1" TO VF VA (1) VA (2) VA (3) VA (4)
    INITIALIZE VA (3) VA (4) ALL TO VALUE
    DISPLAY "V " VF " " VA (1) " " VA (2) " " VA (3) " " VA (4)

    MOVE B"111" TO SF
    MOVE 3 TO SK (1) MOVE B"00111" TO SA (1 1) MOVE B"11100" TO SA (1 2)
    MOVE 1 TO SK (2) MOVE B"10001" TO SA (2 1) MOVE B"11011" TO SA (2 2)
    MOVE 2 TO SK (3) MOVE B"01110" TO SA (3 1) MOVE B"10101" TO SA (3 2)
    SORT ST ON ASCENDING KEY SK
    SET I TO 1
    SEARCH ST AT END DISPLAY "S not found"
       WHEN SA (I 2) = B"10101" INITIALIZE SA (I 2)
    END-SEARCH
    DISPLAY "S " SF " " SK (1) " " SA (1 1) " " SA (1 2)
       " " SK (2) " " SA (2 1) " " SA (2 2)
       " " SK (3) " " SA (3 1) " " SA (3 2)

    MOVE ALL B"1" TO GF GG (1) GG (2) GG (3)
    MOVE 2 TO K
    INITIALIZE GB (K 2)
    DISPLAY "G " GF " " GG (1) " " GG (2) " " GG (3)
    INITIALIZE GG (3) REPLACING BOOLEAN DATA BY B"01"
    DISPLAY "G " GF " " GG (1) " " GG (2) " " GG (3)
    MOVE CORRESPONDING J TO GG (K)
    DISPLAY "G " GF " " GG (1) " " GG (2) " " GG (3)
    STOP RUN.
END PROGRAM PB8572A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8572B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 2.
LINKAGE SECTION.
01 L.
   03 A PIC 1(5) USAGE BIT OCCURS 2.
   03 X PIC X(3).
PROCEDURE DIVISION USING L.
SUB-P.
    MOVE ALL B"1" TO A (1) A (2) MOVE "xyz" TO X
    INITIALIZE A (2)
    DISPLAY "A formal " A (1) " " A (2) " " X
    MOVE ALL B"1" TO A (2)
    INITIALIZE A (K) REPLACING BOOLEAN DATA BY B"10"
    DISPLAY "A formal " A (1) " " A (2) " " X
    INITIALIZE A (1)
    DISPLAY "A formal " A (1) " " A (2) " " X
    GOBACK.
END PROGRAM PB8572B.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8572C.
DATA DIVISION.
LINKAGE SECTION.
01 D.
   03 DX PIC X.
   03 DA PIC 1(5) USAGE BIT OCCURS 2.
PROCEDURE DIVISION USING D.
SUB-P.
    INITIALIZE DA (2) REPLACING BOOLEAN DATA BY B"01"
    GOBACK.
END PROGRAM PB8572C.
