      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-4
      *> rules: [2002-GR-14.8.34.3-4, 2014-GR-14.9.34.3-4,
      *>    2014-FMT-14.9.34.1, GR-14.9.37.4-4, 2002-FMT-14.8.34.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.34.3 GR4: the search starts "from the occurrence
      *> number that corresponds to the value of the search index", the
      *> conditions are evaluated "in the order they are written", and it
      *> proceeds from an occurrence number "not greater than the highest
      *> permissible occurrence number": the last search starts at the
      *> last of the five elements and finds it.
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
           SET IX TO 5
           SEARCH T
               AT END DISPLAY "END LAST"
               WHEN T (IX) = "B"
                   DISPLAY "FOUND AT THE LAST"
           END-SEARCH
           STOP RUN.
