      *>--- conformance-case
      *> id: pb7522-odo-cell-subscript-2002
      *> rules: [2002-GR-13.16.36.3-7, 2002-GR-13.16.36.3-8, 2002-GR-13.16.36.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the occurs-depending subscripts' items lie
      *> in records passed BY REFERENCE: R, whose RI subscripts the
      *> DEPENDING ON object RC (RI), is the argument of a CALL, and
      *> the called program's linkage record L subscripts LC (LI).
      *> Neither changes what the subscript is: §2002:13.16.36.3 GR7
      *> reads data-name-1 at each reference, and the called program's
      *> L is the storage of the argument R passed BY REFERENCE (the
      *> CALL statement, §2002:14.8.4). Every line of the source test
      *> pb7522-odo-record-varying-subscript-2002 is unchanged, and the
      *> called program reads L, which is R, with LI = RI = 2:
      *> LC (2) = 3, so L is 3 + 3 = 6 characters: SUB 000000006 [232XXX].
      *>
      *> kb/Work PB7522 - OCCURS DEPENDING ON objects read through a
      *> run-time subscript, in the same record as the table and in a
      *> file record (§2002:13.16.36.3 GR7).
      *> R: RC(1)=2, RC(2)=3, the subscript RI inside R. With RI=1 the
      *> count is 2 and R is 5 characters. R(4:) as a receiving operand
      *> is the maximum length of the group (GR8b: the object is in the
      *> group), so the four table positions take "X": "231XX". With
      *> RI=2 the count is 3: LENGTH 6, "232XXX".
      *> FR: FC(1)=1, FC(2)=3. The record written with J=1 holds one
      *> element (5 characters), with J=2 three (11), GR9. Read back with
      *> J=1, FC(1) of the record (1) sizes FR: LENGTH 5; with J=2, FC(2)
      *> (3): LENGTH 11 and the three elements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522O2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7522o2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD VARYING FROM 3 TO 17.
       01 FR.
          05 FC PIC 9 OCCURS 2.
          05 E PIC X(3) OCCURS 1 TO 5 DEPENDING ON FC (J).
       WORKING-STORAGE SECTION.
       01 J PIC 9 VALUE 1.
       01 R.
          05 RC PIC 9 OCCURS 2.
          05 RI PIC 9.
          05 RE PIC X OCCURS 1 TO 4 DEPENDING ON RC (RI).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO RC (1)
           MOVE 3 TO RC (2)
           MOVE 1 TO RI
           MOVE ALL "X" TO R (4:)
           DISPLAY "R1 " FUNCTION LENGTH (R) " [" R "]"
           MOVE 2 TO RI
           DISPLAY "R2 " FUNCTION LENGTH (R) " [" R "]"
           OPEN OUTPUT F
           MOVE 1 TO FC (1)
           MOVE 3 TO FC (2)
           MOVE "AAABBBCCC" TO E (1) E (2) E (3)
           MOVE "AAA" TO E (1)
           MOVE "BBB" TO E (2)
           MOVE "CCC" TO E (3)
           WRITE FR
           MOVE 2 TO J
           MOVE 1 TO FC (1)
           MOVE 3 TO FC (2)
           MOVE "AAA" TO E (1)
           MOVE "BBB" TO E (2)
           MOVE "CCC" TO E (3)
           WRITE FR
           CLOSE F
           OPEN INPUT F
           MOVE 1 TO J
           READ F
           DISPLAY "READ1 " FUNCTION LENGTH (FR) " " FC (1) FC (2)
           MOVE 2 TO J
           READ F
           DISPLAY "READ2 " FUNCTION LENGTH (FR) " " FC (1) FC (2)
               " " E (1) E (2) E (3)
           CLOSE F
           CALL "PB7522SB" USING R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522SB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LC PIC 9 OCCURS 2.
          05 LI PIC 9.
          05 LE PIC X OCCURS 1 TO 4 DEPENDING ON LC (LI).
       PROCEDURE DIVISION USING L.
           DISPLAY "SUB " FUNCTION LENGTH (L) " [" L "]"
           GOBACK.
       END PROGRAM PB7522SB.
       END PROGRAM PB7522O2.
