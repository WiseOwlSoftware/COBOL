      *>--- conformance-case
      *> id: 2002-RV-15_19-p2
      *> rules: [2002-RV-15.19-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.19 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N8    PIC 9(8).
       01 WS-N7    PIC 9(7).
       01 WS-N6    PIC 9(6).
       01 WS-N3    PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION FACTORIAL (FUNCTION FACTORIAL (3))
             TO WS-N3
           DISPLAY WS-N3
           MOVE FUNCTION DATE-OF-INTEGER (FUNCTION FACTORIAL (3))
             TO WS-N8
           DISPLAY WS-N8
           MOVE FUNCTION DAY-OF-INTEGER (FUNCTION FACTORIAL (3))
             TO WS-N7
           DISPLAY WS-N7
           MOVE FUNCTION INTEGER-OF-DATE
                (FUNCTION DATE-TO-YYYYMMDD (010101 50 2000))
             TO WS-N6
           DISPLAY WS-N6
           MOVE FUNCTION INTEGER-OF-DAY
                (FUNCTION DAY-TO-YYYYDDD (01001 50 2000))
             TO WS-N6
           DISPLAY WS-N6
           STOP RUN.
