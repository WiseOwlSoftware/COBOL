      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_5
      *> rules: [GR-14.6.2.3.2-L2.5, GR-14.6.2.3.2-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2: "the following occurs in the order
      *> specified": item 1 sets the storage to the fill character of
      *> the INITIALIZE clause, and item 5 is "The address of each based
      *> item is set to null". So the address is null after both. Fails
      *> if the address is not set, or if the fill is laid over it
      *> afterwards.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       OPTIONS.
           INITIALIZE ALL TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC X(5) BASED.
       01 W-ITEM PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           IF ADDRESS OF B-ITEM = NULL
               DISPLAY "INITIAL NULL"
           ELSE
               DISPLAY "INITIAL NOT NULL"
           END-IF
           SET ADDRESS OF B-ITEM TO ADDRESS OF W-ITEM
           IF ADDRESS OF B-ITEM = NULL
               DISPLAY "STILL NULL"
           ELSE
               DISPLAY "NOW SET"
           END-IF
           DISPLAY B-ITEM
           STOP RUN.
