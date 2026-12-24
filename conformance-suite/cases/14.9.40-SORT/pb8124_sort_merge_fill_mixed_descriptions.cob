      *>--- conformance-case
      *> id: pb8124_sort_merge_fill_mixed_descriptions
      *> rules: [GR-14.9.40.4-7, 2002-GR-14.8.36.3-6,
      *>    2014-GR-14.9.36.3-7, GR-14.9.24.4-2, 2002-GR-14.8.23.3-2,
      *>    2014-GR-14.9.23.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8124. ISO 14.9.40.4 GR7 (2002 14.8.36.3 GR6, 2014
      *> 14.9.36.3 GR7): a record with fewer character positions than
      *> the fixed-length sort record is space filled "beginning with
      *> the first character position after the last character in the
      *> record". The USING file U1 has a national and an
      *> alphanumeric record description and no SELECT WHEN clause,
      *> so c) applies: "the record is space filled with alphanumeric
      *> space characters". Its records are the letters AB and CDEF, the
      *> sort record has 8 positions: after the letters each is shown
      *> as spaces. MERGE GR2 (2002 14.8.23.3 GR2, 2014 14.9.23.3 GR2)
      *> is the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8124FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB8124SW.TMP".
           SELECT W ASSIGN TO "PB8124U1.DAT".
           SELECT U1 ASSIGN TO "PB8124U1.DAT".
           SELECT U2 ASSIGN TO "PB8124U2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(8).
       FD W RECORD VARYING FROM 2 TO 6 DEPENDING ON L.
       01 WR PIC X(6).
       FD U1 RECORD VARYING FROM 2 TO 6.
       01 U1N PIC N(3).
       01 U1X PIC X(6).
       FD U2.
       01 U2X PIC X(6).
       WORKING-STORAGE SECTION.
       01 L PIC 9.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-1.
           OPEN OUTPUT W
           MOVE 2 TO L
           MOVE "AB" TO WR
           WRITE WR
           MOVE 4 TO L
           MOVE "CDEF" TO WR
           WRITE WR
           CLOSE W
           OPEN OUTPUT U2
           MOVE "ZZZZZZ" TO U2X
           WRITE U2X
           CLOSE U2
           DISPLAY "SORT"
           SORT SW ASCENDING KEY SR USING U1
               OUTPUT PROCEDURE SHOW-1
           DISPLAY "MERGE"
           MERGE SW ASCENDING KEY SR USING U1 U2
               OUTPUT PROCEDURE SHOW-1
           STOP RUN.
       SHOW-1.
           MOVE "N" TO E
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY "[" SR "]"
               END-RETURN
           END-PERFORM.
