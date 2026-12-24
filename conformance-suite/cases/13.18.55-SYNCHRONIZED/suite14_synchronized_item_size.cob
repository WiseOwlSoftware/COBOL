      *>--- conformance-case
      *> id: suite14_synchronized_item_size
      *> rules: [GR-13.18.55.4-3, GR-13.18.55.4-6, 2014-GR-13.18.55.3-2,
      *>    2014-GR-13.18.55.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The adjustment that SYNCHRONIZED causes "does not affect the
      *> size of the synchronized data item" (§2014:13.18.55.3 GR5,
      *> §2023:13.18.55.4 GR6). Each item has the same FUNCTION
      *> BYTE-LENGTH as an item of the same description without the
      *> clause. The position the clause chooses (GR2) and the sizes
      *> themselves are the implementor's and are not shown.
      *> §2023:13.18.55.4 GR3: where the item of A1 and A4 stands "is
      *> determined by the implementor"; that it stands between
      *> boundaries with its own size is not. Fails if the clause
      *> without LEFT or RIGHT widens or narrows the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SYNZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  FILLER PIC X.
           05  A1     PIC S9(4) BINARY SYNCHRONIZED.
           05  FILLER PIC X.
           05  A2     PIC S9(4) BINARY SYNCHRONIZED LEFT.
           05  FILLER PIC X.
           05  A3     PIC S9(4) BINARY SYNCHRONIZED RIGHT.
           05  FILLER PIC X.
           05  A4     PIC X(3) SYNCHRONIZED.
       01  B1         PIC S9(4) BINARY.
       01  B4         PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BYTE-LENGTH (A1) = FUNCTION BYTE-LENGTH (B1)
               DISPLAY "SYNC SAME" ELSE DISPLAY "SYNC DIFFERS" END-IF.
           IF FUNCTION BYTE-LENGTH (A2) = FUNCTION BYTE-LENGTH (B1)
               DISPLAY "LEFT SAME" ELSE DISPLAY "LEFT DIFFERS" END-IF.
           IF FUNCTION BYTE-LENGTH (A3) = FUNCTION BYTE-LENGTH (B1)
               DISPLAY "RIGHT SAME" ELSE DISPLAY "RIGHT DIFFERS" END-IF.
           IF FUNCTION BYTE-LENGTH (A4) = FUNCTION BYTE-LENGTH (B4)
               DISPLAY "CHARS SAME" ELSE DISPLAY "CHARS DIFFERS" END-IF.
           STOP RUN.
