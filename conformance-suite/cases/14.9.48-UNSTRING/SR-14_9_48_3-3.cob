      *>--- conformance-case
      *> id: SR-14_9_48_3-3
      *> rules: [SR-14.9.48.3-3, 2014-GR-14.9.44.3-11,
      *>    2014-SR-14.9.44.2-3, 2014-SR-14.9.44.2-4, GR-14.9.48.4-11,
      *>    SR-14.9.48.3-4, SR-14.9.48.3-1, 2014-SR-14.9.44.2-1,
      *>    2002-GR-14.8.44.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.3 SR3 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SR1: "Literal-1 and literal-2 shall be literals of the category
      *> alphanumeric or national": the last UNSTRING has a national
      *> literal in both places, and each of them is found.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC N(8) VALUE N"AB,CDE,F".
       01 R1  PIC N(4).
       01 R2  PIC N(4).
       01 R3  PIC N(4).
       01 D1  PIC N(1).
       01 C1  PIC 99 VALUE 0.
       01 T   PIC 99 VALUE 0.
       01  C1-E PIC Z9.
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING SRC DELIMITED BY N","
               INTO R1 DELIMITER IN D1 COUNT IN C1
                    R2
                    R3
               TALLYING IN T
           END-UNSTRING
           IF R1 = N"AB"
              DISPLAY "R1 OK"
           ELSE
              DISPLAY "R1 BAD"
           END-IF
           IF R2 = N"CDE"
              DISPLAY "R2 OK"
           ELSE
              DISPLAY "R2 BAD"
           END-IF
           IF R3 = N"F"
              DISPLAY "R3 OK"
           ELSE
              DISPLAY "R3 BAD"
           END-IF
           IF D1 = N","
              DISPLAY "D1 OK"
           ELSE
              DISPLAY "D1 BAD"
           END-IF
           MOVE C1 TO C1-E
           DISPLAY C1-E
           MOVE T TO T-E
           DISPLAY T-E
           MOVE N"AB,CDE;F" TO SRC
           UNSTRING SRC DELIMITED BY N"," OR N";" INTO R1 R2 R3
           IF R1 = N"AB" AND R2 = N"CDE" AND R3 = N"F"
              DISPLAY "LITERAL-2 OK"
           ELSE
              DISPLAY "LITERAL-2 BAD"
           END-IF
           STOP RUN.
