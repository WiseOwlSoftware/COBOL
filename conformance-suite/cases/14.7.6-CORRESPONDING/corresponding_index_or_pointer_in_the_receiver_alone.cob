      *>--- conformance-case
      *> id: corresponding_index_or_pointer_in_the_receiver_alone
      *> rules: [2002-GR-14.6.5-4, 2014-GR-14.7.5-4, GR-14.7.6-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.7.6 4) (§2014:14.7.5 4), §2002:14.6.5 4)): two items
      *> correspond only if "Neither data item" is of class index,
      *> object, or pointer, among others.
      *> IXR of the receiving group R1 is an index data item and PTR of
      *> R2 a pointer; the items of these names in the sending group are
      *> alphanumeric. Only A corresponds and is moved. IXR keeps the
      *> occurrence number 3 of IX, so the element shown is C, and PTR
      *> the address of W.
      *> Fails if only the class of the sending item is looked at: the
      *> program is then refused or the two items change.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031CIP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDEF".
          05 E PIC X OCCURS 6 TIMES INDEXED BY IX.
       01 W PIC X.
       01 S.
          05 IXR PIC X VALUE "6".
          05 PTR PIC X VALUE "P".
          05 A PIC X VALUE "A".
       01 R1.
          05 IXR USAGE IS INDEX.
          05 A PIC X.
       01 PT-T TYPEDEF STRONG.
          05 PTR USAGE IS POINTER.
          05 A PIC X.
       01 R2 TYPE PT-T.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3
           SET IXR OF R1 TO IX
           SET IX TO 1
           SET PTR OF R2 TO ADDRESS OF W
           MOVE "-" TO A OF R1 A OF R2
           MOVE CORRESPONDING S TO R1
           MOVE CORRESPONDING S TO R2
           SET IX TO IXR OF R1
           DISPLAY A OF R1 " " E (IX)
           IF PTR OF R2 = ADDRESS OF W
               DISPLAY A OF R2 " POINTER KEPT"
           ELSE
               DISPLAY A OF R2 " POINTER CHANGED"
           END-IF
           STOP RUN.
