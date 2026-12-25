      *>--- conformance-case
      *> id: screen_name_qualified_by_a_screen_name
      *> rules: [2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1, FMT-8.4.2.2.2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1.1, format 5: a screen-name is followed by IN or
      *> OF and a screen-name.
      *> FLD is an item of both screens. That of S1 takes its value from
      *> a valid number. That of S2 takes it from BAD, whose content is
      *> XX: the reference to it as a sending operand sets
      *> EC-DATA-INCOMPATIBLE to exist (§2002:14.5.12.2 GR1), and the
      *> declarative shows that the second statement names the item of
      *> S2. A compiler that takes the first FLD for both prints the
      *> last line of the program instead.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GOOD PIC 99 VALUE 12.
       01 BAD-X PIC XX VALUE "XX".
       01 BAD REDEFINES BAD-X PIC 99.
       01 R1 PIC X(4) VALUE "NONE".
       01 RESULT-LINE PIC X(60).
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 S1.
          05 FLD LINE 1 COLUMN 1 PIC 99 FROM GOOD.
       01 S2.
          05 FLD LINE 2 COLUMN 1 PIC 99 FROM BAD.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D-P.
           MOVE SPACES TO RESULT-LINE
           STRING "FLD OF S1 " R1 DELIMITED BY SIZE INTO RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY "FLD IN S2 IS THE INVALID ONE"
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY FLD OF S1
           MOVE "OK" TO R1
           DISPLAY FLD IN S2
           DISPLAY RESULT-GAP
           DISPLAY "FLD IN S2 IS ANOTHER"
           STOP RUN.
