      *>--- conformance-case
      *> id: format_numeric_leaves_a_bit_item
      *> rules: [GR-13.18.24.4-6, 2014-GR-13.18.24.3-6,
      *>    2002-GR-13.16.22.3-6]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.3-23, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR6 (§2014:13.18.24.3 GR6, §2002:13.16.22.3
      *> GR6): FORMAT NUMERIC selects "data items described with class
      *> numeric and a usage other than national or display". F-B has
      *> such a usage, BIT, but its class is boolean, so it is not
      *> selected, and "it is transferred as is with no conversion or
      *> formatting taking place" (GR7), as is F-X. The file without
      *> the FORMAT clause reads the record as it is in
      *> working-storage.
      *> Fails if the items are selected by their usage alone: the bits
      *> are written as a number with a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTNBIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fmtnbit.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "fmtnbit.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT NUMERIC DATA.
       01  F-REC.
           05  F-B PIC 1(8) USAGE BIT.
           05  F-X PIC X(2).
       FD  B RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
       01  B-REC PIC X(100).
       WORKING-STORAGE SECTION.
       01  W-G.
           05  W-B PIC 1(8) USAGE BIT VALUE B"10110010".
           05  W-X PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE W-B TO F-B
           MOVE W-X TO F-X
           WRITE F-REC
           CLOSE F
           OPEN INPUT B
           READ B AT END DISPLAY "NO RECORD" END-READ
           IF B-REC (1:FUNCTION LENGTH (W-G)) = W-G
               DISPLAY "TRANSFERRED AS IS"
           ELSE
               DISPLAY "FORMATTED"
           END-IF
           CLOSE B
           STOP RUN.
