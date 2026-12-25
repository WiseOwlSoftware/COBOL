      *>--- conformance-case
      *> id: fn85-types-of-the-functions
      *> rules: [1989-GR-A.2.3-p1, 1989-GR-A.2.32.1-p1,
      *>    1989-GR-A.2.33.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.3: functions "are elementary data items and return
      *> alphanumeric, numeric, or integer values." PICTURE: the move
      *> of an elementary alphanumeric item to an XBX item edits it, so
      *> the letters stand around a space; a move of a group item would
      *> not edit. ALPHANUMERIC and NUMERIC use a function of each type
      *> as its type is used. MOD requires integers (§1989:A.2.28.3
      *> AR1), so ORD-MAX and ORD-MIN can be its argument only if they
      *> are integer functions (§1989:A.2.32.1, §1989:A.2.33.1): the
      *> greatest value is the second one and the least value the third
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-EDIT  PIC XBX.
       01  WS-TEXT  PIC X(3).
       01  WS-N     PIC 9.
       01  WS-N-X REDEFINES WS-N PIC X.
       PROCEDURE DIVISION.
       P-1.
           MOVE FUNCTION UPPER-CASE ("ab") TO WS-EDIT
           DISPLAY "PICTURE      [" WS-EDIT "]"
           MOVE FUNCTION REVERSE ("cba") TO WS-TEXT
           DISPLAY "ALPHANUMERIC [" WS-TEXT "]"
           COMPUTE WS-N = 2 * FUNCTION NUMVAL ("2.5")
           DISPLAY "NUMERIC      [" WS-N-X "]"
           COMPUTE WS-N =
               FUNCTION MOD (FUNCTION ORD-MAX (1 9 3) 5)
           DISPLAY "ORD-MAX      [" WS-N-X "]"
           COMPUTE WS-N =
               FUNCTION MOD (FUNCTION ORD-MIN (5 9 3) 5)
           DISPLAY "ORD-MIN      [" WS-N-X "]"
           STOP RUN.
