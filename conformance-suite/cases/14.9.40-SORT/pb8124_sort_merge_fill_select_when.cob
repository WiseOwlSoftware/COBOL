      *>--- conformance-case
      *> id: pb8124_sort_merge_fill_select_when
      *> rules: [GR-14.9.40.4-7, 2002-GR-14.8.36.3-6,
      *>    2014-GR-14.9.36.3-7, GR-14.9.24.4-2, 2002-GR-14.8.23.3-2,
      *>    2014-GR-14.9.23.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8124. ISO 14.9.40.4 GR7 b) (2002 14.8.36.3 GR6 b),
      *> 2014 14.9.36.3 GR7 b)) and MERGE GR2 b): the SELECT WHEN
      *> clause of the CODE-SET file U1 selects the description of
      *> each record, and the record is filled with the space of that
      *> description. The 4-byte record "A" "ab" is selected as the
      *> alphanumeric group and takes 032 from byte 5 on; the
      *> national record takes 000 032 pairs. U2 has one alphanumeric
      *> description, c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8124FS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB8124SX.TMP".
           SELECT U1 ASSIGN TO "PB8124V1.DAT".
           SELECT U2 ASSIGN TO "PB8124V2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(8).
       FD U1 CODE-SET IS AL
           RECORD VARYING FROM 2 TO 6 DEPENDING ON L.
       01 U1N PIC N(3) SELECT WHEN IS-NAT.
          88 IS-NAT VALUE N"N  ".
       01 U1X SELECT WHEN OTHER.
          05 U1X-K PIC N.
          05 U1X-D PIC X(4).
       FD U2.
       01 U2X PIC X(6).
       WORKING-STORAGE SECTION.
       01 L PIC 9.
       01 E PIC X.
       01 I PIC 99.
       01 B PIC 999.
       PROCEDURE DIVISION.
       MAIN-1.
           OPEN OUTPUT U1
           MOVE 4 TO L
           MOVE N"A" TO U1X-K
           MOVE "ab" TO U1X-D
           WRITE U1X
           MOVE 6 TO L
           MOVE N"N" TO U1N
           WRITE U1N
           CLOSE U1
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
                   NOT AT END PERFORM BYTES-1
               END-RETURN
           END-PERFORM.
       BYTES-1.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 8
               COMPUTE B = FUNCTION ORD (SR (I:1)) - 1
               DISPLAY B " " WITH NO ADVANCING
           END-PERFORM
           DISPLAY ".".
