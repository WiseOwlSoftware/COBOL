      *>--- conformance-case
      *> id: GR-13_18_57_4-4
      *> rules: [GR-13.18.57.4-4, 2002-GR-13.16.55.3-4,
      *>    2014-GR-13.18.57.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR4: a BASED clause of the subject of the
      *> entry applies, whether or not the type declaration has one.
      *> T-REC has no BASED clause and B-ITEM has one, so B-ITEM is a
      *> based item: with its address set to that of SRC it shows ABC
      *> and DEF, and a MOVE to its second part changes SRC. U-REC and
      *> C-ITEM both have the clause.
      *> §2014:13.18.57.3 GR4 and §2002:13.16.55.3 GR4 are the same.
      *> Fails if the clause of the subject is ignored and only that of
      *> the type counts: B-ITEM would have storage of its own, and SRC
      *> would keep DEF.
      *> D-ITEM has no BASED clause and its type has one, which is then
      *> not ignored: D-ITEM has no address at first, and shows ABC
      *> when it has that of SRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TBASED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF.
          05 T-A PIC X(3).
          05 T-B PIC X(3).
       01 U-REC TYPEDEF BASED.
          05 U-A PIC X(3).
       01 SRC.
          05 FILLER PIC X(6) VALUE "ABCDEF".
       01 B-ITEM TYPE T-REC BASED.
       01 C-ITEM TYPE U-REC BASED.
       01 D-ITEM TYPE U-REC.
       PROCEDURE DIVISION.
           SET ADDRESS OF B-ITEM TO ADDRESS OF SRC
           DISPLAY T-A OF B-ITEM
           DISPLAY T-B OF B-ITEM
           MOVE "XYZ" TO T-B OF B-ITEM
           DISPLAY SRC
           SET ADDRESS OF C-ITEM TO ADDRESS OF SRC
           DISPLAY U-A OF C-ITEM
           IF ADDRESS OF D-ITEM = NULL
               DISPLAY "NO ADDRESS"
           ELSE
               DISPLAY "AN ADDRESS"
           END-IF
           SET ADDRESS OF D-ITEM TO ADDRESS OF SRC
           DISPLAY U-A OF D-ITEM
           STOP RUN.
