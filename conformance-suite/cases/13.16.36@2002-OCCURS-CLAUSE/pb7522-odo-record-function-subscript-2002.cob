      *>--- conformance-case
      *> id: pb7522-odo-record-function-subscript-2002
      *> rules: [2002-GR-13.16.36.3-7, 2002-GR-13.16.36.3-8, 2002-GR-13.16.36.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> R (4:) is filled again when RI is 2: the elements above the
      *> count of the first filling have an undefined content
      *> (§2002:13.16.36.3 GR7).
      *> kb/Work PB7522 - the clause's subscript is written as a
      *> function-identifier, FUNCTION MOD (V, 10), where the source
      *> test writes V. A subscript is an arithmetic expression
      *> (§2002:8.4.1.2.1), and an arithmetic expression may be an
      *> identifier referencing a numeric data item (§2002:8.8.1 p1),
      *> which a numeric function-identifier is. The subscript is
      *> evaluated where the clause identifies its operand, each time,
      *> as the data-name V was: V holds one digit, so MOD (V, 10) is V
      *> and every line below is the source test's.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:8.8.1 p1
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
          05 E PIC X(3) OCCURS 1 TO 5
              DEPENDING ON FC (FUNCTION MOD (J, 10)).
       WORKING-STORAGE SECTION.
       01 J PIC 9 VALUE 1.
       01 R.
          05 RC PIC 9 OCCURS 2.
          05 RI PIC 9.
          05 RE PIC X OCCURS 1 TO 4
              DEPENDING ON RC (FUNCTION MOD (RI, 10)).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO RC (1)
           MOVE 3 TO RC (2)
           MOVE 1 TO RI
           MOVE ALL "X" TO R (4:)
           DISPLAY "R1 " FUNCTION LENGTH (R) " [" R "]"
           MOVE 2 TO RI
           MOVE ALL "X" TO R (4:)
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
           STOP RUN.
       END PROGRAM PB7522O2.
