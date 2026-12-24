*>--- conformance-case
*> id: pb8572_initialize_bit_element_in_a_dynamic_table
*> rules: [GR-14.9.20.4-4, GR-14.9.20.4-10, GR-8.5.1.6.3-p1]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8572: INITIALIZE of one element of a table of usage bit that is in a dynamic-capacity table, or is one,
*> in an external record and in one of working-storage.
*>
*> ISO 14.9.20.4 GR4: the effect is "as though a series of implicit MOVE or SET statements, each of which has an
*> elementary data item as its receiving operand, were executed", so only the bits of the element named change. ISO
*> 8.5.1.6.3 puts element 2 of A at "the next bit position in storage" after element 1.
*>
*> 1  A (2 2), five bits between two elements that keep theirs, in the second occurrence of T.
*> 2  D (2), an occurrence of a dynamic-capacity table of bits.
*> 3  the record: "all the elements of the table up to current capacity" (GR10) receive B"01", zero filled on the
*>    right, and X keeps its content.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8572D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 2.
01 E EXTERNAL.
   03 F PIC 1(3) USAGE BIT.
   03 T OCCURS DYNAMIC CAPACITY IN C1 FROM 2 TO 5.
      05 A PIC 1(5) USAGE BIT OCCURS 3.
      05 X PIC X.
   03 D PIC 1(3) USAGE BIT OCCURS DYNAMIC CAPACITY IN C2 FROM 3 TO 5.
01 W.
   03 F PIC 1(3) USAGE BIT.
   03 T OCCURS DYNAMIC CAPACITY IN C3 FROM 2 TO 5.
      05 A PIC 1(5) USAGE BIT OCCURS 3.
      05 X PIC X.
   03 D PIC 1(3) USAGE BIT OCCURS DYNAMIC CAPACITY IN C4 FROM 3 TO 5.
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL B"1" TO F OF E
       A OF E (1 1) A OF E (1 2) A OF E (1 3)
       A OF E (2 1) A OF E (2 2) A OF E (2 3)
       D OF E (1) D OF E (2) D OF E (3)
    MOVE "z" TO X OF E (1) X OF E (2)
    INITIALIZE A OF E (K 2)
    DISPLAY "1 " A OF E (2 1) " " A OF E (2 2) " " A OF E (2 3)
       " " X OF E (2) " " A OF E (1 2)
    INITIALIZE D OF E (K)
    DISPLAY "2 " D OF E (1) " " D OF E (2) " " D OF E (3)
    INITIALIZE E REPLACING BOOLEAN DATA BY B"01"
    DISPLAY "3 " F OF E " " A OF E (1 1) " " A OF E (1 3)
       " " A OF E (2 2) " " D OF E (3) " " X OF E (1)
    MOVE ALL B"1" TO F OF W
       A OF W (1 1) A OF W (1 2) A OF W (1 3)
       A OF W (2 1) A OF W (2 2) A OF W (2 3)
       D OF W (1) D OF W (2) D OF W (3)
    MOVE "z" TO X OF W (1) X OF W (2)
    INITIALIZE A OF W (K 2)
    DISPLAY "1 " A OF W (2 1) " " A OF W (2 2) " " A OF W (2 3)
       " " X OF W (2) " " A OF W (1 2)
    INITIALIZE D OF W (K)
    DISPLAY "2 " D OF W (1) " " D OF W (2) " " D OF W (3)
    INITIALIZE W REPLACING BOOLEAN DATA BY B"01"
    DISPLAY "3 " F OF W " " A OF W (1 1) " " A OF W (1 3)
       " " A OF W (2 2) " " D OF W (3) " " X OF W (1)
    STOP RUN.
END PROGRAM PB8572D.
