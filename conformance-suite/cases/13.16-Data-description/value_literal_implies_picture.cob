      *>--- conformance-case
      *> id: value_literal_implies_picture
      *> rules: [SR-13.16.3-9, 2014-SR-13.16.2-9, 2002-SR-13.16.58.2-12,
      *>    SR-13.18.60.3-13, SR-13.18.63.3-4, SR-13.18.63.3-5,
      *>    SR-13.18.63.3-10, 2014-SR-13.18.63.2-4,
      *>    2014-SR-13.18.63.2-5, 2014-SR-13.18.63.2-6,
      *>    2002-SR-13.16.61.2-4, 2002-SR-13.16.61.2-5,
      *>    2002-SR-13.16.61.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR9: the PICTURE clause may be omitted for an
      *> elementary item whose VALUE clause has an alphanumeric,
      *> boolean or national literal. The implied picture is X, 1 or N
      *> of the literal's length: X(5) for W-A, 1(3) for W-B and N(2)
      *> for W-N.
      *> A sender longer than the item shows the implied size and
      *> class: WORLDWIDE keeps WORLD, and the national item keeps two
      *> characters. The boolean and national results are compared,
      *> since their display is not fixed. LENGTH counts 5, 3 and 2. An
      *> implied member is part of its group: HELLO, then XY. The items
      *> are shown through W-SHOW, nine characters with a PICTURE of
      *> its own.
      *> §2023:13.18.63.3 SR4, SR5 and SR10: the literal shall not
      *> exceed "the size indicated by an explicit PICTURE clause", so
      *> no such bound applies to these items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A VALUE "HELLO".
       01  W-B VALUE B"101".
       01  W-N VALUE N"AB".
       01  W-G.
           05  W-G1 VALUE "HELLO".
           05  W-G2 PIC X(2) VALUE "XY".
       01  W-LEN PIC Z9.
       01  W-SHOW PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W-A TO W-SHOW
           DISPLAY "[" W-SHOW "]"
           MOVE FUNCTION LENGTH (W-A) TO W-LEN
           DISPLAY "LENGTH " W-LEN
           MOVE FUNCTION LENGTH (W-B) TO W-LEN
           DISPLAY "LENGTH " W-LEN
           MOVE FUNCTION LENGTH (W-N) TO W-LEN
           DISPLAY "LENGTH " W-LEN
           IF W-B = B"101"
               DISPLAY "BOOLEAN VALUE"
           ELSE
               DISPLAY "BOOLEAN WRONG"
           END-IF
           IF W-N = N"AB"
               DISPLAY "NATIONAL VALUE"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF
           MOVE "WORLDWIDE" TO W-A
           MOVE W-A TO W-SHOW
           DISPLAY "[" W-SHOW "]"
           MOVE N"XYZ" TO W-N
           IF W-N = N"XY"
               DISPLAY "NATIONAL TWO"
           ELSE
               DISPLAY "NATIONAL NOT TWO"
           END-IF
           MOVE W-G1 TO W-SHOW
           DISPLAY "[" W-SHOW "]"
           IF W-G = "HELLOXY"
               DISPLAY "GROUP OF SEVEN"
           ELSE
               DISPLAY "GROUP WRONG"
           END-IF
           STOP RUN.
