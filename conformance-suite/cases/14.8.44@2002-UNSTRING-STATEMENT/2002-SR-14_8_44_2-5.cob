      *>--- conformance-case
      *> id: 2002-SR-14_8_44_2-5
      *> rules: [2002-SR-14.8.44.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.2 SR5 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(8) VALUE "AB,CDE,F".
       01 F1 PIC X(5).
       01 F2 PIC X(5).
       01 F3 PIC X(5).
       01 C1 PIC 9(2).
       01 C2 PIC 9(2).
       01 C3 PIC 9(2).
       01 T PIC 9(2) VALUE 0.
       01  C1-E PIC Z9.
       01  C2-E PIC Z9.
       01  C3-E PIC Z9.
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY ","
               INTO F1 COUNT IN C1
                    F2 COUNT IN C2
                    F3 COUNT IN C3
               TALLYING IN T
           END-UNSTRING
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           MOVE C3 TO C3-E
           DISPLAY C1-E " " C2-E " " C3-E
           MOVE T TO T-E
           DISPLAY T-E
           DISPLAY "[" F2 "]"
           STOP RUN.
