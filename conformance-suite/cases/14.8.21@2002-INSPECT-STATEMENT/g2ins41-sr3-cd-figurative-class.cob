      *>--- conformance-case
      *> id: g2ins41-sr3-cd-figurative-class
      *> rules: [2002-SR-14.8.21.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR3: a figurative constant as literal-1,
      *> literal-2 or literal-4 "refers to an implicit one character
      *> data item. When identifier-1 is of class national, the class
      *> of the figurative constant is national; when identifier-1 is
      *> of class boolean, the figurative constant is of class
      *> boolean and only the figurative constant ZERO may be
      *> specified; otherwise, the class of the figurative constant
      *> is alphanumeric." The inspected items are items of a
      *> communication record. The national item N"A B" holds one
      *> national space, the boolean item B"1010" two boolean zeros,
      *> and the alphanumeric item "A BC" two spaces, each counted
      *> alone because the constant is one character long.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 PIC 9 VALUE 0.
       01 C2 PIC 9 VALUE 0.
       01 C3 PIC 9 VALUE 0.
       01 C4 PIC 9 VALUE 0.
       01 C5 PIC 9 VALUE 0.
       01 E1 PIC X.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CR.
          05 CN PIC N(3) VALUE N"A B".
          05 CB PIC 1(4) VALUE B"1010".
          05 CX PIC X(5) VALUE "A  BC".
          05 CY PIC X(4) VALUE "AB C".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT CN TALLYING C1 FOR ALL SPACE.
           MOVE C1 TO E1.
           DISPLAY "1 NATIONAL SPACE=" E1.
           INSPECT CB TALLYING C2 FOR ALL ZERO.
           MOVE C2 TO E1.
           DISPLAY "2 BOOLEAN ZERO=" E1.
           INSPECT CX TALLYING C3 FOR ALL SPACE.
           MOVE C3 TO E1.
           DISPLAY "3 ALNUM SPACE=" E1.
           INSPECT CX TALLYING C4 FOR CHARACTERS BEFORE INITIAL SPACE.
           MOVE C4 TO E1.
           DISPLAY "4 BEFORE SPACE=" E1.
           INSPECT CN TALLYING C5 FOR CHARACTERS AFTER INITIAL SPACE.
           MOVE C5 TO E1.
           DISPLAY "5 AFTER NATIONAL SPACE=" E1.
           INSPECT CY CONVERTING SPACE TO "*".
           DISPLAY "6 CY=" CY.
           STOP RUN.
       END PROGRAM G2INS41.
