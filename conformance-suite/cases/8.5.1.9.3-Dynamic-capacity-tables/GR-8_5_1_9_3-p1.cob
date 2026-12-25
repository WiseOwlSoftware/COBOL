      *>--- conformance-case
      *> id: GR-8_5_1_9_3-p1
      *> rules: [GR-8.5.1.9.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.9.3. Growth of a dynamic-capacity table. An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(3) OCCURS DYNAMIC CAPACITY IN C FROM 0 INITIALIZED.
       01 A.
          05 S PIC X(3) OCCURS DYNAMIC CAPACITY IN C2 FROM 0.
       01 E PIC ZZ9.
       01 SRC PIC X(5) VALUE "q,r,s".
       PROCEDURE DIVISION.
           ADD 1 TO T(2)
           MOVE C TO E DISPLAY "ADD " E
           COMPUTE T(4) = 5
           MOVE C TO E DISPLAY "CMP " E
           SUBTRACT 1 FROM 3 GIVING T(6)
           MOVE C TO E DISPLAY "GIV " E
           MOVE 9 TO T OF G (8)
           MOVE C TO E DISPLAY "QUA " E
           INITIALIZE T(9)
           MOVE C TO E DISPLAY "INI " E
           STRING "ab" DELIMITED BY SIZE INTO S(2)
           MOVE C2 TO E DISPLAY "STR " E
           UNSTRING SRC DELIMITED BY "," INTO S(3) S(4)
           MOVE C2 TO E DISPLAY "UNS " E " " S(3) S(4)
           ACCEPT S(6) FROM DATE
           MOVE C2 TO E DISPLAY "ACC " E
           MOVE "z" TO S(8)(2:1)
           MOVE C2 TO E DISPLAY "RM " E "[" S(8)(2:1) "]"
           STOP RUN.
