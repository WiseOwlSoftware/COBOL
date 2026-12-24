      *>--- conformance-case
      *> id: pb8371_variable_group_odo_argument_by_content
      *> rules: [GR-14.8.2.2-p4, GR-14.2.3-9, GR-8.5.1.12.2-p2,
      *>    2014-GR-14.8.1.1-p4, 2014-GR-14.2.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the packing of the bit table of B (8.5.1.6.3).
      *>
      *> kb/Work PB8371: a variable-length group that ends in an
      *> OCCURS DEPENDING table, as an argument of CALL.
      *>
      *> ISO 14.8.2.2: "For an occurs-depending group item passed by
      *> content, the length of the argument is determined by the rules
      *> of the OCCURS clause for a sending data item"; by reference
      *> "the maximum length is used". OC is 2 and the maximum 5.
      *> 8.5.1.12.3: a table opposite a dynamic-capacity one has the
      *> capacity of "the value of the DEPENDING operand".
      *>
      *> D1 D2 D3  a dynamic-capacity formal has the capacity 2 by
      *>     content and 5 by reference, for characters, packed bits
      *>     and elements with a dynamic-length item.
      *> S1  a formal with an OCCURS DEPENDING table: its record has
      *>     the maximum length (14.2.3 GR9) and the argument is moved
      *>     to it, so the occurrences 3 to 5 are spaces.
      *> F1  a fixed-length formal, likewise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8371C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC PIC 9.
       01 I PIC 9.
       01 G.
          05 GD PIC X OCCURS DYNAMIC CAPACITY DC FROM 1 TO 5.
          05 GX PIC X VALUE "g".
          05 GT PIC X OCCURS 0 TO 5 DEPENDING ON OC.
       01 B.
          05 BD PIC X OCCURS DYNAMIC CAPACITY BC FROM 1 TO 5.
          05 BX PIC X VALUE "b".
          05 BT PIC 1(3) USAGE BIT OCCURS 0 TO 5 DEPENDING ON OC.
       01 E.
          05 EX PIC X VALUE "e".
          05 ET OCCURS 0 TO 5 DEPENDING ON OC.
             10 ED PIC X DYNAMIC LENGTH.
             10 EF PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "d" TO GD(1) BD(1).
           MOVE 5 TO OC.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE I TO GT(I) EF(I)
               MOVE "xy" TO ED(I)
               MOVE B"101" TO BT(I)
           END-PERFORM.
           MOVE 2 TO OC.
           DISPLAY "CONTENT".
           CALL "D1" AS NESTED USING BY CONTENT G.
           CALL "D2" AS NESTED USING BY CONTENT B.
           CALL "D3" AS NESTED USING BY CONTENT E.
           CALL "S1" AS NESTED USING BY CONTENT G BY CONTENT OC.
           CALL "F1" AS NESTED USING BY CONTENT G.
           DISPLAY "REFERENCE".
           CALL "D1" AS NESTED USING BY REFERENCE G.
           CALL "D2" AS NESTED USING BY REFERENCE B.
           CALL "D3" AS NESTED USING BY REFERENCE E.
           CALL "S1" AS NESTED USING BY REFERENCE G BY CONTENT OC.
           CALL "F1" AS NESTED USING BY REFERENCE G.
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AD PIC X OCCURS DYNAMIC CAPACITY CA FROM 1 TO 5.
          05 AX PIC X.
          05 AT1 PIC X OCCURS DYNAMIC CAPACITY CB FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CB TO N.
           DISPLAY "D1 " AD(1) AX N " " AT1(1) AT1(N).
           GOBACK.
       END PROGRAM D1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AD PIC X OCCURS DYNAMIC CAPACITY CA FROM 1 TO 5.
          05 AX PIC X.
          05 AT1 PIC 1(3) USAGE BIT
             OCCURS DYNAMIC CAPACITY CB FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CB TO N.
           DISPLAY "D2 " AD(1) AX N " " AT1(1) AT1(N).
           GOBACK.
       END PROGRAM D2.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AX PIC X.
          05 AT1 OCCURS DYNAMIC CAPACITY CB FROM 0 TO 9.
             10 AD PIC X DYNAMIC LENGTH.
             10 AF PIC X.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CB TO N.
           DISPLAY "D3 " AX N " " AD(1) AF(1) AD(N) AF(N).
           GOBACK.
       END PROGRAM D3.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A.
          05 AD PIC X OCCURS DYNAMIC CAPACITY CA FROM 1 TO 5.
          05 AX PIC X.
          05 AT1 PIC X OCCURS 0 TO 5 DEPENDING ON N.
       01 N PIC 9.
       PROCEDURE DIVISION USING A N.
       MAIN-PARA.
           MOVE 5 TO N.
           DISPLAY "S1 " AD(1) AX
               " [" AT1(1) AT1(2) AT1(3) AT1(4) AT1(5) "]".
           GOBACK.
       END PROGRAM S1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A.
          05 AD PIC X OCCURS 1.
          05 AX PIC X.
          05 AT1 PIC X OCCURS 5.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           DISPLAY "F1 [" A "]".
           GOBACK.
       END PROGRAM F1.

       END PROGRAM PB8371C.
