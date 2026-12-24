      *>--- conformance-case
      *> id: pb9227_based_storage_by_element
      *> rules: [GR-14.9.3.4-7, GR-14.9.20.4-5, GR-14.9.20.4-6, GR-13.18.5.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9227. Based storage is stored into one element at a
      *> time, and each store reaches its own positions only.
      *> 1. §2023:14.9.3.4 GR7: ALLOCATE INITIALIZED is INITIALIZE WITH
      *>    FILLER ALL TO VALUE THEN TO DEFAULT: the VALUE of each
      *>    item, the FILLER included, else space or zero by category.
      *> 2. A store into A (2) and a store through V, a description of
      *>    the same storage (§2023:13.18.5.4 GR1), change two
      *>    positions each.
      *> 3. INITIALIZE with no phrase: spaces and zeros by category
      *>    (§2023:14.9.20.4 GR6), and the FILLER, no receiving item
      *>    without the FILLER phrase (GR5a), keeps its content.
      *> 4. A copy MOVEd out before a store keeps what it received.
      *> 5. A second allocation is other storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9227.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 W PIC X(22).
       01 R BASED.
          05 H PIC X(2) VALUE "HH".
          05 T OCCURS 3 TIMES.
             10 A PIC X(2) VALUE "AB".
             10 N PIC 99 VALUE 7.
             10 FILLER PIC X VALUE "-".
             10 D PIC X.
          05 Z PIC 99.
       01 V BASED.
          05 VC PIC X(22).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE R INITIALIZED RETURNING P
           DISPLAY "1[" R "]"
           SET ADDRESS OF V TO P
           MOVE "xy" TO A (2)
           DISPLAY "2[" VC "]"
           MOVE "ZZ" TO VC (3:2)
           DISPLAY "2[" A (1) "][" A (2) "][" A (3) "]"
           MOVE R TO W
           INITIALIZE R
           DISPLAY "3[" VC "]"
           DISPLAY "4[" W "]"
           ALLOCATE R INITIALIZED RETURNING Q
           MOVE "QQ" TO H
           DISPLAY "5[" R "]"
           DISPLAY "5[" VC "]"
           SET ADDRESS OF R TO P
           DISPLAY "5[" R "]"
           FREE P Q
           STOP RUN.
