      *>--- conformance-case
      *> id: suite23_code_set_every_item_both_ways
      *> rules: [GR-13.18.13.4-3, GR-13.18.13.4-6]
      *> accept: {from: 2023}
      *> requires: [A.3-27, A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.13.4 GR3: with no SELECT WHEN clause "the specified
      *> alphabet is used for code-set conversion of all data items in
      *> each record". GR6: on output each native character is replaced
      *> by its associated coded character, on input each coded
      *> character by its native one. STANDARD-1 is the alphabet of
      *> every implementation; its characters correspond to the native
      *> ones (§2023:12.3.7.4 GR7c), so what is written through it is
      *> read back through it, whatever character set is native.
      *> F has two record descriptions: a group of two text items and
      *> a number with a separate sign, and one elementary item. The
      *> second file description reads the same records, divided
      *> another way. The REWRITE converts a replaced record too.
      *> Fails if one direction is not converted, or if an item after
      *> the first of a record, or the second record description, is
      *> left out: with a native set other than ISO/IEC 646 the text
      *> would come back changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CSEV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23csev.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "s23csev.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS STD.
       01  F-ONE.
           05  F-A PIC X(4).
           05  F-N PIC S99 SIGN IS LEADING SEPARATE CHARACTER.
           05  F-Z PIC X(3).
       01  F-TWO PIC X(10).
       FD  B CODE-SET IS STD.
       01  B-REC.
           05  B-LEFT  PIC X(3).
           05  B-RIGHT PIC X(7).
       WORKING-STORAGE SECTION.
       01  W-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AZaz" TO F-A.
           MOVE -12 TO F-N.
           MOVE "$,." TO F-Z.
           WRITE F-ONE.
           MOVE "Second (2)" TO F-TWO.
           WRITE F-TWO.
           CLOSE F.
           PERFORM SHOW-P.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           MOVE +34 TO F-N.
           REWRITE F-ONE.
           CLOSE F.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE "N" TO W-END.
           OPEN INPUT B.
           PERFORM UNTIL W-END = "Y"
               READ B AT END MOVE "Y" TO W-END
                   NOT AT END DISPLAY "[" B-LEFT "|" B-RIGHT "]"
               END-READ
           END-PERFORM.
           CLOSE B.
