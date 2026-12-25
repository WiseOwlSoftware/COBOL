*>--- conformance-case
*> id: length_of_a_group_with_a_dynamic_table
*> rules: [RV-15.50.4-7, RV-15.50.4-8, 2014-RV-15.46.3-7, 2014-RV-15.46.3-8,
*>    2014-SR-14.9.35.2-30, SR-14.9.39.3-30, GR-8.5.4-7,
*>    2014-GR-8.5.4-7]
*> accept: {from: 2014}
*> requires: [A.4.4, A.4.5]
*> source-format: free
*>---
*> §2014:15.46.3 RV7 and §2023:15.50.4 RV7: the length of a variable-length
*> group is the sum of its fixed items, the current lengths of its
*> dynamic-length items and the lengths of its dynamic-capacity tables "based
*> on their current capacity": 4 + 3 * 2 + 3 = 13, then 4 + 1 * 2 + 5 = 11.
*> A group of a fixed item and two tables, of 2 * 2 and 3 * 3 positions, has
*> 4 + 4 + 9 = 17: every table counts.
*> With capacity 0 and length 0 only the fixed item is left: 4.
*> The elements of a dynamic-capacity table hold a fixed character and a
*> dynamic-length item each: 2 + (1 + 1) + (1 + 4) = 9.
*> J has a national item of dynamic length, 3 characters long: "the current length of argument-1 in bytes" (RV6) is
*> added to the 2 of the fixed item. A compiler that adds the number of its characters has 5.
*> RV8: with PHYSICAL the value is that without it if the group is where it
*> is defined, else "only the length of the implementor-defined pointer",
*> which does not change with the contents. So the two values are those
*> without PHYSICAL, or both are the same.
*> Fails if one table alone counts (8 or 13), if an empty table counts for
*> an element, if the items in the elements count as nothing (4), if a table counts with its largest or least capacity, if a
*> dynamic-length item counts as nothing, or if PHYSICAL gives a third
*> value.
IDENTIFICATION DIVISION.
PROGRAM-ID. LENDYNT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GF PIC X(4).
   05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
   05 GD PIC X DYNAMIC LENGTH.
01 H.
   05 HF PIC X(4).
   05 HT PIC X(2) OCCURS DYNAMIC CAPACITY IN HC.
   05 HU PIC X(3) OCCURS DYNAMIC CAPACITY IN HD.
01 K.
   05 KF PIC X(2).
   05 KT OCCURS DYNAMIC CAPACITY IN KC.
      10 KA PIC X.
      10 KD PIC X DYNAMIC LENGTH.
01 J.
   05 JF PIC X(2).
   05 JN PIC N DYNAMIC LENGTH.
01 L1 PIC 99.
01 L2 PIC 99.
01 P1 PIC 99.
01 P2 PIC 99.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "F" TO GF
    SET GC TO 3
    MOVE "abc" TO GD
    MOVE FUNCTION LENGTH(G) TO L1
    MOVE FUNCTION LENGTH(G PHYSICAL) TO P1
    MOVE L1 TO E
    DISPLAY "CAPACITY 3, LENGTH 3 " E
    SET GC TO 1
    MOVE "abcde" TO GD
    MOVE FUNCTION LENGTH(G) TO L2
    MOVE FUNCTION LENGTH(G PHYSICAL) TO P2
    MOVE L2 TO E
    DISPLAY "CAPACITY 1, LENGTH 5 " E
    IF (P1 = L1 AND P2 = L2) OR (P1 = P2 AND P1 > 0)
        DISPLAY "PHYSICAL"
    ELSE DISPLAY "PHYSICAL WRONG" END-IF
    SET GC TO 0
    MOVE "" TO GD
    MOVE FUNCTION LENGTH(G) TO L1
    MOVE L1 TO E
    DISPLAY "CAPACITY 0, LENGTH 0 " E
    MOVE "F" TO HF
    SET HC TO 2
    SET HD TO 3
    MOVE FUNCTION LENGTH(H) TO L1
    MOVE L1 TO E
    DISPLAY "TWO TABLES 2 AND 3   " E
    MOVE "F" TO KF
    SET KC TO 2
    MOVE "k" TO KA(1) KA(2)
    MOVE "a" TO KD(1)
    MOVE "bcde" TO KD(2)
    MOVE FUNCTION LENGTH(K) TO L1
    MOVE L1 TO E
    DISPLAY "ITEMS IN THE TABLE   " E
    MOVE "F" TO JF
    MOVE N"ABC" TO JN
    IF FUNCTION LENGTH(J) = 2 + FUNCTION BYTE-LENGTH(N"ABC")
        DISPLAY "NATIONAL MEMBER"
    ELSE DISPLAY "NATIONAL MEMBER WRONG" END-IF
    STOP RUN.
