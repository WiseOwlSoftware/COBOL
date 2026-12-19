      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-5
      *> rules: [2002-GR-14.8.44.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR5 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC   PIC X(11) VALUE "ABC,DEF,GHI".
       01 RCV   PIC X(3)  VALUE SPACES.
       01 PTR   PIC 99    VALUE 5.
       01  PTR-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING SRC DELIMITED BY ","
               INTO RCV
               WITH POINTER PTR
           END-UNSTRING
           DISPLAY "A=" RCV
           MOVE PTR TO PTR-E
           DISPLAY "P=" PTR-E
           STOP RUN.
