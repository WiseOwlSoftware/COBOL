      *>--- conformance-case
      *> id: 2002-RV-15_23-p2
      *> rules: [2002-RV-15.23-p2, 2014-RV-15.25-p1, 2014-RV-15.25-p2,
      *>    2002-RV-15.23-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.23: "The type of the function is alphanumeric." With no
      *> exception raised, EXCEPTION-FILE returns two alphanumeric zeros
      *> (§2002:15.23.2 RV1a): moved to PIC X(31) it is "00" padded with
      *> spaces, and it compares equal to the alphanumeric literal "00".
      *> §2002:15.23 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(31) VALUE ALL "Z".
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-FILE TO WS-TEXT
           DISPLAY "[" WS-TEXT "]"
           IF FUNCTION EXCEPTION-FILE = "00"
               DISPLAY "COMPARE OK"
           ELSE
               DISPLAY "COMPARE BAD"
           END-IF
           STOP RUN.
