      *>--- conformance-case
      *> id: pb8372_odo_group_invoke_argument_by_content
      *> rules: [GR-14.8.2.2-p4, GR-14.2.3-9, GR-8.5.1.12.2-p2,
      *>    2014-GR-14.8.1.1-p4, 2014-GR-14.2.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the packing of the bit table of B (8.5.1.6.3).
      *>
      *> kb/Work PB8372: a group with an OCCURS DEPENDING table as an
      *> argument of INVOKE.
      *>
      *> ISO 14.8.2.2: "For an occurs-depending group item passed by
      *> content, the length of the argument is determined by the rules
      *> of the OCCURS clause for a sending data item"; by reference
      *> "the maximum length is used". OC is 2 and the maximum 5, so
      *> each method shows 2 by content and 5 by reference: the
      *> capacity of its table is "the value of the DEPENDING operand"
      *> (8.5.1.12.3).
      *>
      *> MX  a fixed-length group of characters.
      *> MB  a fixed-length group of packed bits.
      *> MV  a variable-length group.
      *> MF  a variable-length group, to a fixed-length formal: the
      *>     occurrences 3 to 5 are spaces by content (14.2.3 GR9).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8372K.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MX.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AX PIC X.
          05 AT1 PIC X OCCURS DYNAMIC CAPACITY CB FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CB TO N.
           DISPLAY "MX " AX N " " AT1(1) AT1(N).
           GOBACK.
       END METHOD MX.
       IDENTIFICATION DIVISION.
       METHOD-ID. MB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AX PIC X.
          05 AT1 PIC 1(3) USAGE BIT
             OCCURS DYNAMIC CAPACITY CB FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CB TO N.
           DISPLAY "MB " AX N " " AT1(1) AT1(N).
           GOBACK.
       END METHOD MB.
       IDENTIFICATION DIVISION.
       METHOD-ID. MV.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AD PIC X OCCURS DYNAMIC CAPACITY CA FROM 1 TO 5.
          05 AX PIC X.
          05 AT1 PIC X OCCURS DYNAMIC CAPACITY CB FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CB TO N.
           DISPLAY "MV " AD(1) AX N " " AT1(1) AT1(N).
           GOBACK.
       END METHOD MV.
       IDENTIFICATION DIVISION.
       METHOD-ID. MF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A.
          05 AD PIC X OCCURS 1.
          05 AX PIC X.
          05 AT1 PIC X OCCURS 5.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           DISPLAY "MF [" A "]".
           GOBACK.
       END METHOD MF.
       END FACTORY.
       END CLASS PB8372K.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8372M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8372K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC PIC 9.
       01 I PIC 9.
       01 X1.
          05 XX PIC X VALUE "x".
          05 XT PIC X OCCURS 0 TO 5 DEPENDING ON OC.
       01 B.
          05 BX PIC X VALUE "b".
          05 BT PIC 1(3) USAGE BIT OCCURS 0 TO 5 DEPENDING ON OC.
       01 G.
          05 GD PIC X OCCURS DYNAMIC CAPACITY DC FROM 1 TO 5.
          05 GX PIC X VALUE "g".
          05 GT PIC X OCCURS 0 TO 5 DEPENDING ON OC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "d" TO GD(1).
           MOVE 5 TO OC.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE I TO XT(I) GT(I)
               MOVE B"110" TO BT(I)
           END-PERFORM.
           MOVE 2 TO OC.
           INVOKE PB8372K "MX" USING BY CONTENT X1.
           INVOKE PB8372K "MB" USING BY CONTENT B.
           INVOKE PB8372K "MV" USING BY CONTENT G.
           INVOKE PB8372K "MF" USING BY CONTENT G.
           INVOKE PB8372K "MX" USING BY REFERENCE X1.
           INVOKE PB8372K "MB" USING BY REFERENCE B.
           INVOKE PB8372K "MV" USING BY REFERENCE G.
           INVOKE PB8372K "MF" USING BY REFERENCE G.
           STOP RUN.
       END PROGRAM PB8372M.
