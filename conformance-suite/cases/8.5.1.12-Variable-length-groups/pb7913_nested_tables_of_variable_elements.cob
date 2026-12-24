      *>--- conformance-case
      *> id: pb7913_nested_tables_of_variable_elements
      *> rules: [GR-8.5.1.12.2-p2,
      *>    GR-14.6.9.2-1,
      *>    GR-14.6.9.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7913. Fixed tables of variable-length elements
      *> opposite OCCURS DYNAMIC tables, with a table inside the
      *> element. §2023:8.5.1.12.3 (§2014:8.5.1.9.2): tables match
      *> "when the byte length of their elements is equal and their
      *> elements are compatible", which asks the same question of the
      *> tables inside them.
      *>  1  TB has two elements, TA three: the third of TA is space
      *>     filled (§2023:14.6.9.2 item 2), ZA is moved
      *>  2  §2023:14.6.9.4 (§2014:8.5.1.6.3.5.3): in the space-filled
      *>     element "the current capacity of the dynamic table is
      *>     unaffected, and each element of the dynamic table is
      *>     space-filled": UA stays at three elements of two spaces
      *>  3  the third element of TA is spaces: equal
      *>  4  TA to TB: three elements; UB is a table of two, so UA(3)'s
      *>     third element is not moved
      *>  6  TC holds TW, a fixed table of variable-length elements,
      *>     and TF is the same: item by item inside the pair TC, TE
      *>  8  TC and TG are both fixed, TW corresponds to TH
      *> 10  and back
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> elements holding a table that is dynamic in one group only
       01 A1.
          05 TA OCCURS 3.
             10 FA PIC X.
             10 UA PIC XX OCCURS DYNAMIC CAPACITY IN CUA.
          05 ZA PIC X VALUE "z".
       01 B1.
          05 TB OCCURS DYNAMIC CAPACITY IN CB.
             10 FB PIC X.
             10 UB PIC XX OCCURS 2.
          05 ZB PIC X VALUE "y".
       01 I PIC 9.
      *> nested fixed tables of elements holding a dynamic-length item
       01 A2.
          05 TC OCCURS 2.
             10 TW OCCURS 2.
                15 FW PIC X.
                15 DD PIC X DYNAMIC LENGTH.
       01 B2.
          05 TE OCCURS DYNAMIC CAPACITY IN CE.
             10 TF OCCURS 2.
                15 FF PIC X.
                15 DF PIC X DYNAMIC LENGTH.
       01 B3.
          05 TG OCCURS 2.
             10 TH OCCURS DYNAMIC CAPACITY IN CTH.
                15 FH PIC X.
                15 DH PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE "1" TO FB(1)
           MOVE "aa" TO UB(1 1)
           MOVE "bb" TO UB(1 2)
           MOVE "2" TO FB(2)
           MOVE "cc" TO UB(2 1)
           MOVE "dd" TO UB(2 2)
           MOVE "ee" TO UA(3 1)
           MOVE "ff" TO UA(3 2)
           MOVE "gg" TO UA(3 3)
           MOVE B1 TO A1
           DISPLAY "1 " FA(1) UA(1 1) UA(1 2) FA(2) UA(2 1) UA(2 2)
             "[" FA(3) "]" ZA
           DISPLAY "2 [" UA(3 1) UA(3 2) UA(3 3) "]"
           IF A1 = B1 DISPLAY "3 EQUAL" ELSE DISPLAY "3 NOT" END-IF
           MOVE "3" TO FA(3)
           MOVE "hh" TO UA(3 1)
           MOVE A1 TO B1
           DISPLAY "4 " CB " " FB(1) UB(1 1) UB(1 2) FB(3) UB(3 1)
             "[" UB(3 2) "]" ZB
           IF A1 = B1 DISPLAY "5 EQUAL" ELSE DISPLAY "5 NOT" END-IF
           MOVE "a" TO FW(1 1)
           MOVE "b" TO FW(1 2)
           MOVE "c" TO FW(2 1)
           MOVE "d" TO FW(2 2)
           MOVE "A" TO DD(1 1)
           MOVE "BB" TO DD(1 2)
           MOVE "CCC" TO DD(2 1)
           MOVE "DDDD" TO DD(2 2)
           MOVE A2 TO B2
           DISPLAY "6 " CE " " FF(1 1) DF(1 1) FF(1 2) DF(1 2)
             FF(2 1) DF(2 1) FF(2 2) DF(2 2)
           IF A2 = B2 DISPLAY "7 EQUAL" ELSE DISPLAY "7 NOT" END-IF
           MOVE A2 TO B3
           DISPLAY "8 " FH(1 1) DH(1 1) FH(1 2) DH(1 2)
             FH(2 1) DH(2 1) FH(2 2) DH(2 2)
           IF A2 = B3 DISPLAY "9 EQUAL" ELSE DISPLAY "9 NOT" END-IF
           MOVE B3 TO A2
           IF A2 = B2 DISPLAY "10 EQUAL" ELSE DISPLAY "10 NOT" END-IF
           STOP RUN.
