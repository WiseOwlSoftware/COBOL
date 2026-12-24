      *>--- conformance-case
      *> id: suite14_sort_by_native_and_ucs_4
      *> rules: [GR-12.3.7.4-7, 2014-GR-12.3.6.3-7, 2002-GR-12.2.6.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.3 GR7: "The ALPHABET clause provides a means of
      *> relating a name to a specified coded character set or collating
      *> sequence, or both."
      *> Table 7 gives NATIVE and UCS-4 a collating sequence. NATIVE is
      *> the one a SORT uses without the phrase, and ISO/IEC 10646
      *> places the digits before the capital letters and those before
      *> the small letters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W89YAPV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NV IS NATIVE
           ALPHABET U4 FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 4.
       01 S PIC X(4).
       01 NT.
          05 NE PIC N OCCURS 4.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "aA9b" TO T
           SORT E ASCENDING E
           MOVE T TO S
           MOVE "aA9b" TO T
           SORT E ASCENDING E COLLATING SEQUENCE IS NV
           IF S = T DISPLAY "NATIVE IS THE DEFAULT"
           ELSE DISPLAY "NATIVE DIFFERS" END-IF
           MOVE N"a" TO NE(1)
           MOVE N"A" TO NE(2)
           MOVE N"9" TO NE(3)
           MOVE N"b" TO NE(4)
           SORT NE ASCENDING NE
               COLLATING SEQUENCE FOR NATIONAL IS U4
           IF NE(1) = N"9" AND NE(2) = N"A"
               AND NE(3) = N"a" AND NE(4) = N"b"
               DISPLAY "UCS-4 IN CODE ORDER"
           ELSE
               DISPLAY "UCS-4 WRONG"
           END-IF
           STOP RUN.
