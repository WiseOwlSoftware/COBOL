      *>--- conformance-case
      *> id: pb7033_linkage_index_names_85
      *> rules: [1985-GR-X.4.1-p3, 1985-SR-X.4.1.1-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.1 p3: the Linkage Section "is used for describing
      *> data that is available through the calling program but is to
      *> be referred to in both the calling and the called program",
      *> and "In the case of index-names, no such correspondence is
      *> established and index-names in the called and calling programs
      *> always refer to separate indices". PB7033-LA passes TAB, a
      *> table with the index-name IA, and sets IA to 3; PB7033-LB
      *> describes the same storage in its Linkage Section as LK-TAB
      *> with the index-name IB, sets IB to 1 and changes that entry.
      *> LB's IB does not move IA, so after the call LA's line "LA TAB"
      *> reads the third entry through IA and "LA FIRST" shows the
      *> first entry LB changed (the table storage is shared).
      *> §1985:X.4.1.1 SR2: each noncontiguous Linkage item has the
      *> level-number 77, a data-name and a PICTURE clause or USAGE IS
      *> INDEX: LB declares the 77-level items LK-FLAG (PICTURE) and
      *> LK-IX (USAGE IS INDEX), the second left unused by the
      *> calling program's USING list but present as a 77-level item.
      *> The legs fail if LB's index changes LA's, the table storage is
      *> not shared (the line "LA FIRST" would read the original
      *> value), or a 77-level Linkage item is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-LA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB.
           05  ENTRY-X PIC X(3) OCCURS 3 TIMES INDEXED BY IA.
       77  FLAG-A PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ONE" TO ENTRY-X (1).
           MOVE "TWO" TO ENTRY-X (2).
           MOVE "TRE" TO ENTRY-X (3).
           SET IA TO 3.
           CALL "PB7033-LB" USING TAB FLAG-A.
           DISPLAY "LA TAB " ENTRY-X (IA).
           DISPLAY "LA FIRST " ENTRY-X (1).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-LB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-TAB.
           05  LK-ENTRY PIC X(3) OCCURS 3 TIMES INDEXED BY IB.
       77  LK-FLAG PIC X.
       77  LK-IX USAGE IS INDEX.
       PROCEDURE DIVISION USING LK-TAB LK-FLAG.
       LB-PARA.
           SET IB TO 1.
           DISPLAY "LB FLAG " LK-FLAG.
           DISPLAY "LB ENTRY " LK-ENTRY (IB).
           MOVE "NEW" TO LK-ENTRY (IB).
           EXIT PROGRAM.
       END PROGRAM PB7033-LB.
       END PROGRAM PB7033-LA.
