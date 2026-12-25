      *>--- conformance-case
      *> id: pb7862_capacity_register_occurs_depending
      *> rules: [GR-13.18.38.4-15, 2014-GR-13.18.38.3-15,
      *>     SR-13.18.38.3-32, 2014-SR-13.18.38.2-32,
      *>    2014-SR-13.18.38.2-30, SR-13.18.38.3-30]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> kb/Work PB7862. "Data-name-3 defines a numeric data item that
      *> contains the current capacity of the associated table" (2014
      *> 13.18.38.3 GR15, 2023 13.18.38.4 GR15). OCCURS DEPENDING ON
      *> only reads data-name-1, so the register may be written there;
      *> SR32 bars it as a receiving item alone. Line 1: 2 occurrences,
      *> then 4 after SET. Line 2: the same type placed twice defines
      *> two registers, each named through its own record (SR30, second
      *> sentence): 3 and 5. Line 3: a contained program counts by its
      *> container's GLOBAL register.
      *> Each group is filled after its register has its value, for the
      *> content above the count is undefined; the MOVE of ALL fills as
      *> many occurrences as the register says.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T GLOBAL.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9.
       01 G.
          05 F PIC X OCCURS 1 TO 9 DEPENDING ON CAP.
       01 TT TYPEDEF.
          05 D PIC X OCCURS DYNAMIC CAPACITY IN DC FROM 1 TO 9.
       01 A TYPE TT.
       01 B.
          02 BB TYPE TT.
       01 CA.
          05 C1 PIC X OCCURS 1 TO 9 DEPENDING ON DC OF A.
       01 CB.
          05 C2 PIC X OCCURS 1 TO 9 DEPENDING ON DC OF B.
       PROCEDURE DIVISION.
           MOVE ALL "g" TO G.
           DISPLAY "[" G "]" WITH NO ADVANCING.
           SET CAP TO 4.
           MOVE ALL "g" TO G.
           DISPLAY "[" G "]".
           SET DC OF A TO 3.
           SET DC OF B TO 5.
           MOVE ALL "x" TO CA.
           MOVE ALL "y" TO CB.
           DISPLAY "[" CA "][" CB "]".
           CALL "PB7862I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H.
          05 H1 PIC X OCCURS 1 TO 9 DEPENDING ON CAP.
       PROCEDURE DIVISION.
           MOVE ALL "z" TO H.
           DISPLAY "[" H "]".
           EXIT PROGRAM.
       END PROGRAM PB7862I.
       END PROGRAM PB7862O.
