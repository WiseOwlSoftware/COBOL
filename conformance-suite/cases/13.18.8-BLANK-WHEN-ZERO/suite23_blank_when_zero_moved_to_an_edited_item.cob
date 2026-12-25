      *>--- conformance-case
      *> id: suite23_blank_when_zero_moved_to_an_edited_item
      *> rules: [GR-13.18.8.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.8.4 GR3: when the subject of the BLANK WHEN
      *> ZERO clause is a sending item, "the object of an operation
      *> is a numeric or numeric-edited data item, and the content
      *> of the sending data item is all spaces, the value of the
      *> sending data item is considered to be zero." B is all
      *> spaces after MOVE 0, and the numeric-edited E gets the
      *> edited zero. The alphanumeric X is no such object: it gets
      *> the characters of B, which are spaces.
      *> A compiler that moves the spaces as text prints spaces in
      *> E, or fails on them. One that takes B for zero whatever the
      *> receiving item prints 000 in X.
      *> With 5 in B its content is 005, not all spaces, and E gets the
      *> value 5. A compiler that takes each such sender for zero prints
      *> 0.00 there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23BZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9(3) BLANK WHEN ZERO.
       01  E PIC ZZ9.99.
       01  X PIC X(3) VALUE "QQQ".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO B
           IF B = SPACES
               DISPLAY "B IS SPACES"
           END-IF
           MOVE B TO E
           DISPLAY "[" E "]"
           MOVE B TO X
           DISPLAY "[" X "]"
           MOVE 5 TO B
           MOVE B TO E
           DISPLAY "[" E "]"
           STOP RUN.
