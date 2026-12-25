      *>--- conformance-case
      *> id: reference_modified_item_is_elementary_alphanumeric_85
      *> rules: [1985-GR-IV.4.3.8.4.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.4.4 (5): "The unique data item is considered
      *> an elementary data item without the JUSTIFIED clause", and
      *> one of an alphanumeric edited or a numeric edited item is
      *> alphanumeric. A MOVE to it aligns at the left, fills with
      *> spaces and edits nothing.
      *> J: A goes to the first of the three positions, not to the
      *> last.
      *> AE: the four letters fill the whole of XXBXX without its B.
      *> ED: 12 stands at the left of ZZ9, where an edited 12 is at
      *> the right.
      *> GP: the three characters 005 of a group are an elementary
      *> item, so the MOVE to ZZ9 edits them; a group move copies 005.
      *> Fails if the modified item keeps the JUSTIFIED clause or the
      *> PICTURE of the item it is part of.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMELEM85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J PIC X(5) JUSTIFIED RIGHT.
       01  AE PIC XXBXX.
       01  ED PIC ZZ9.
       01  GP.
           05  GA PIC X VALUE "0".
           05  GB PIC X(3) VALUE "057".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO J.
           MOVE "A" TO J (1:3).
           DISPLAY "J=[" J "]".
           MOVE "ABCD" TO AE (1:5).
           DISPLAY "AE=[" AE "]".
           MOVE "12" TO ED (1:3).
           DISPLAY "ED=[" ED "]".
           MOVE GP (1:3) TO ED.
           DISPLAY "GP=[" ED "]".
           STOP RUN.
