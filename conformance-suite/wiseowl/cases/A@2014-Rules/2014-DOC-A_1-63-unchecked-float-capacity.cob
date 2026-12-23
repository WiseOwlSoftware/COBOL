      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-float-capacity
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-TABLE-LIMIT  the capacity stays 2.
      *> EC-DATA-OVERFLOW  1.0E+300 leaves FLOAT-BINARY-32 an infinity.
      *> EC-DATA-NOT-FINITE  a fixed-point receiver of it holds 0; the
      *>     comparison uses the infinity.
      *> EC-FLOW-SEARCH  the SET of the table being searched is not
      *>     executed; the SET of another table is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP FROM 2.
       01 K PIC 9.
       01 G3.
          05 E3 PIC 9 OCCURS DYNAMIC CAPACITY IN CP3 FROM 3 TO 8
             INDEXED BY IX.
       01 G4.
          05 E4 PIC 9 OCCURS DYNAMIC CAPACITY IN CP4 FROM 1 TO 8.
       01 F64 FLOAT-BINARY-64.
       01 F32 FLOAT-BINARY-32.
       01 F9 PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CAP TO 3000000000
           MOVE CAP TO K
           DISPLAY "TABLE-LIMIT " K
           MOVE 1.0E+300 TO F64
           MOVE F64 TO F32
           IF F32 IS NUMERIC DISPLAY "OV NUMERIC" 
              ELSE DISPLAY "OV NOT NUMERIC".
           IF F32 IS FLOAT-INFINITY DISPLAY "OV INFINITY".
           MOVE F32 TO F9
           DISPLAY "NOT-FINITE MOVE " F9
           MOVE 7 TO F9
           ADD F32 1 GIVING F9
           DISPLAY "NOT-FINITE ADD " F9
           IF F32 > 5 DISPLAY "NOT-FINITE GREATER".
           MOVE 1 TO E3 (1)
           MOVE 2 TO E3 (2)
           MOVE 3 TO E3 (3)
           SET IX TO 1
           SEARCH E3
               WHEN E3 (IX) = 2
                   SET CP3 TO 6
                   SET CP4 TO 5
           END-SEARCH
           MOVE CP3 TO K
           DISPLAY "FLOW-SEARCH " K
           MOVE CP4 TO K
           DISPLAY "OTHER TABLE " K
           STOP RUN.
