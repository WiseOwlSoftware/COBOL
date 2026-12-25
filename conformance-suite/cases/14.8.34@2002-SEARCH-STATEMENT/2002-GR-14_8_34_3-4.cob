      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-4
      *> rules: [2002-GR-14.8.34.3-4, 2014-GR-14.9.34.3-4,
      *>    2014-FMT-14.9.34.1, GR-14.9.37.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.34.3 GR4 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHSER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-DATA  PIC X(5) VALUE "ABCAB".
       01  TBL REDEFINES TBL-DATA.
           05  T  PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N  PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3
           SEARCH T
               AT END DISPLAY "END1"
               WHEN T (IX) = "A"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND A AT " N-E
           END-SEARCH
           SET IX TO 2
           SEARCH T
               AT END DISPLAY "END2"
               WHEN T (IX) NOT = "Z"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FIRST " N-E
               WHEN T (IX) = "B"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "SECOND " N-E
           END-SEARCH
           SET IX TO 5
           SEARCH T
               AT END DISPLAY "NOT FOUND C"
               WHEN T (IX) = "C"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND C AT " N-E
           END-SEARCH
           STOP RUN.
