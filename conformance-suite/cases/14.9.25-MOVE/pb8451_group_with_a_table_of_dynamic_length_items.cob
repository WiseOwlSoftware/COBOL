      *>--- conformance-case
      *> id: pb8451_group_with_a_table_of_dynamic_length_items
      *> rules: [GR-14.9.25.4-9, GR-14.6.9.2-p1, GR-8.5.1.11.2-p1,
      *>    RV-15.50.4-7]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8451: a variable-length group whose
      *> dynamic-capacity table has elements that hold only
      *> dynamic-length items.
      *>
      *> ISO 14.9.25.4 GR9a: "the table in the sending group is moved
      *> to the corresponding table in the receiving group"; 14.6.9.2:
      *> the receiving table becomes "a copy of the sending table", so
      *> it takes its capacity too. 8.5.1.11.2: an item of variable
      *> length "behaves in all respects as though it were in fact
      *> contiguous with its neighbors whenever a procedural operation
      *> is applied to a group containing it", so DISPLAY of the group
      *> shows the table's items in order. A compiler that takes a
      *> table whose elements have no fixed part for a dynamic-length
      *> item loses the whole table.
      *>
      *> 1  the capacity and items of the group after MOVE A1 to it.
      *> 2  DISPLAY of the group, and FUNCTION LENGTH (15.50.4 rule
      *>    7).
      *> 3  comparison with the sender, and after a change of one
      *>    item.
      *> 4  MOVE of the group to A1, at capacity 2.
      *> 5  a table in the table, and a fixed table beside it.
      *> 6  national items: LENGTH counts two positions for each.
      *> 7  two such groups in one record, one moved to the other.
      *>
      *> The group is in turn a plain record, an external one and one
      *> whose address is taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8451A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 TYPEDEF.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1.
             10 D PIC X DYNAMIC LENGTH.
          05 K PIC X.
       01 S2 TYPEDEF.
          05 T OCCURS DYNAMIC FROM 1.
             10 U OCCURS DYNAMIC FROM 1.
                15 D PIC X DYNAMIC LENGTH.
             10 V OCCURS 2.
                15 W PIC X DYNAMIC LENGTH.
       01 S3 TYPEDEF.
          05 T OCCURS DYNAMIC FROM 1.
             10 D PIC N USAGE NATIONAL DYNAMIC LENGTH.
          05 K PIC N USAGE NATIONAL.
       01 S4 TYPEDEF.
          05 G1.
             10 T OCCURS DYNAMIC FROM 1.
                15 D PIC X DYNAMIC LENGTH.
          05 G2.
             10 T OCCURS DYNAMIC FROM 1.
                15 D PIC X DYNAMIC LENGTH.
       01 A1 TYPE S1.
       01 A2 TYPE S2.
       01 A3 TYPE S3.
       01 P1 TYPE S1.
       01 P2 TYPE S2.
       01 P3 TYPE S3.
       01 P4 TYPE S4.
       01 E1 EXTERNAL TYPE S1.
       01 E2 EXTERNAL TYPE S2.
       01 E3 EXTERNAL TYPE S3.
       01 E4 EXTERNAL TYPE S4.
       01 R1 TYPE S1.
       01 R2 TYPE S2.
       01 R3 TYPE S3.
       01 R4 TYPE S4.
       01 PT USAGE POINTER.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "q" TO D OF A1 (1). MOVE "rs" TO D OF A1 (2).
           MOVE "tuv" TO D OF A1 (3). MOVE "w" TO K OF A1.
           MOVE "a" TO D OF A2 (1 1). MOVE "b" TO D OF A2 (1 2).
           MOVE "c" TO W OF A2 (1 2). MOVE "d" TO D OF A2 (2 1).
           MOVE "e" TO W OF A2 (2 1).
           MOVE N"a" TO D OF A3 (1). MOVE N"bc" TO D OF A3 (2).
           MOVE N"k" TO K OF A3.
           DISPLAY "PLAIN".
           MOVE "S" TO D OF P1 (1).
           MOVE A1 TO P1. MOVE C OF P1 TO N.
           DISPLAY "1 " N D OF P1 (1) "," D OF P1 (2) "," D OF P1 (3)
               "," K OF P1.
           MOVE FUNCTION LENGTH (P1) TO N. DISPLAY "2 " P1 N.
           IF P1 = A1 DISPLAY "3 EQUAL" ELSE DISPLAY "3 ?".
           MOVE "x" TO D OF P1 (2).
           IF P1 > A1 DISPLAY "3 GREATER" ELSE DISPLAY "3 ?".
           SET C OF P1 TO 2. MOVE "yz" TO D OF P1 (1).
           MOVE P1 TO A1. MOVE C OF A1 TO N.
           DISPLAY "4 " N A1.
           SET C OF A1 TO 3. MOVE "q" TO D OF A1 (1).
           MOVE "rs" TO D OF A1 (2). MOVE "tuv" TO D OF A1 (3).
           MOVE A2 TO P2. MOVE FUNCTION LENGTH (P2) TO N.
           DISPLAY "5 " D OF P2 (1 1) D OF P2 (1 2) W OF P2 (1 2)
               D OF P2 (2 1) W OF P2 (2 1) "," P2 N.
           MOVE A3 TO P3. MOVE FUNCTION LENGTH (P3) TO N.
           IF D OF P3 (1) = N"a" AND D OF P3 (2) = N"bc"
              AND K OF P3 = N"k" AND P3 = A3
              DISPLAY "6 OK" N ELSE DISPLAY "6 ?".
           MOVE "zz" TO D OF G1 OF P4 (1).
           MOVE "x" TO D OF G2 OF P4 (1).
           DISPLAY "7 " G1 OF P4 "," G2 OF P4.
           MOVE G2 OF P4 TO G1 OF P4.
           MOVE "yy" TO D OF G2 OF P4 (1).
           DISPLAY "7 " D OF G1 OF P4 (1) "," D OF G2 OF P4 (1).
           DISPLAY "EXTERNAL".
           MOVE "S" TO D OF E1 (1).
           MOVE A1 TO E1. MOVE C OF E1 TO N.
           DISPLAY "1 " N D OF E1 (1) "," D OF E1 (2) "," D OF E1 (3)
               "," K OF E1.
           MOVE FUNCTION LENGTH (E1) TO N. DISPLAY "2 " E1 N.
           IF E1 = A1 DISPLAY "3 EQUAL" ELSE DISPLAY "3 ?".
           MOVE "x" TO D OF E1 (2).
           IF E1 > A1 DISPLAY "3 GREATER" ELSE DISPLAY "3 ?".
           SET C OF E1 TO 2. MOVE "yz" TO D OF E1 (1).
           MOVE E1 TO A1. MOVE C OF A1 TO N.
           DISPLAY "4 " N A1.
           SET C OF A1 TO 3. MOVE "q" TO D OF A1 (1).
           MOVE "rs" TO D OF A1 (2). MOVE "tuv" TO D OF A1 (3).
           MOVE A2 TO E2. MOVE FUNCTION LENGTH (E2) TO N.
           DISPLAY "5 " D OF E2 (1 1) D OF E2 (1 2) W OF E2 (1 2)
               D OF E2 (2 1) W OF E2 (2 1) "," E2 N.
           MOVE A3 TO E3. MOVE FUNCTION LENGTH (E3) TO N.
           IF D OF E3 (1) = N"a" AND D OF E3 (2) = N"bc"
              AND K OF E3 = N"k" AND E3 = A3
              DISPLAY "6 OK" N ELSE DISPLAY "6 ?".
           MOVE "zz" TO D OF G1 OF E4 (1).
           MOVE "x" TO D OF G2 OF E4 (1).
           DISPLAY "7 " G1 OF E4 "," G2 OF E4.
           MOVE G2 OF E4 TO G1 OF E4.
           MOVE "yy" TO D OF G2 OF E4 (1).
           DISPLAY "7 " D OF G1 OF E4 (1) "," D OF G2 OF E4 (1).
           DISPLAY "ADDRESS OF".
           SET PT TO ADDRESS OF R1.
           SET PT TO ADDRESS OF R2.
           SET PT TO ADDRESS OF R3.
           SET PT TO ADDRESS OF R4.
           MOVE "S" TO D OF R1 (1).
           MOVE A1 TO R1. MOVE C OF R1 TO N.
           DISPLAY "1 " N D OF R1 (1) "," D OF R1 (2) "," D OF R1 (3)
               "," K OF R1.
           MOVE FUNCTION LENGTH (R1) TO N. DISPLAY "2 " R1 N.
           IF R1 = A1 DISPLAY "3 EQUAL" ELSE DISPLAY "3 ?".
           MOVE "x" TO D OF R1 (2).
           IF R1 > A1 DISPLAY "3 GREATER" ELSE DISPLAY "3 ?".
           SET C OF R1 TO 2. MOVE "yz" TO D OF R1 (1).
           MOVE R1 TO A1. MOVE C OF A1 TO N.
           DISPLAY "4 " N A1.
           SET C OF A1 TO 3. MOVE "q" TO D OF A1 (1).
           MOVE "rs" TO D OF A1 (2). MOVE "tuv" TO D OF A1 (3).
           MOVE A2 TO R2. MOVE FUNCTION LENGTH (R2) TO N.
           DISPLAY "5 " D OF R2 (1 1) D OF R2 (1 2) W OF R2 (1 2)
               D OF R2 (2 1) W OF R2 (2 1) "," R2 N.
           MOVE A3 TO R3. MOVE FUNCTION LENGTH (R3) TO N.
           IF D OF R3 (1) = N"a" AND D OF R3 (2) = N"bc"
              AND K OF R3 = N"k" AND R3 = A3
              DISPLAY "6 OK" N ELSE DISPLAY "6 ?".
           MOVE "zz" TO D OF G1 OF R4 (1).
           MOVE "x" TO D OF G2 OF R4 (1).
           DISPLAY "7 " G1 OF R4 "," G2 OF R4.
           MOVE G2 OF R4 TO G1 OF R4.
           MOVE "yy" TO D OF G2 OF R4 (1).
           DISPLAY "7 " D OF G1 OF R4 (1) "," D OF G2 OF R4 (1).
           STOP RUN.
