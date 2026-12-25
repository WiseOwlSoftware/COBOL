      *>--- conformance-case
      *> id: suite02_format_numeric_leaves_display_items
      *> rules: [GR-13.18.24.4-7, 2014-GR-13.18.24.3-7,
      *>    2002-GR-13.16.22.3-7, 2002-GR-13.16.22.3-6, 2014-GR-13.18.24.3-6, GR-13.18.24.4-6]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.3-23, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR7 (§2014:13.18.24.3 GR7,
      *> §2002:13.16.22.3 GR7): "If a data item is not selected for
      *> formatting, it is transferred as is with no conversion or
      *> formatting taking place." FORMAT NUMERIC selects the
      *> numeric items "with class numeric and a usage other than
      *> national or display" (GR6). F-D has usage display, so the
      *> file without the FORMAT clause reads its two characters as
      *> they are in working-storage.
      *> A compiler that formats F-D writes its sign as a character
      *> of its own, and the four characters are not equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02FNL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s02fnl.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "s02fnl.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT NUMERIC DATA.
       01  F-REC.
           05  F-D PIC S99.
           05  F-X PIC X(2).
       FD  B RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
       01  B-REC PIC X(100).
       WORKING-STORAGE SECTION.
       01  W-G.
           05  W-D PIC S99 VALUE -12.
           05  W-X PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE W-D TO F-D
           MOVE W-X TO F-X
           WRITE F-REC
           CLOSE F
           OPEN INPUT B
           READ B AT END DISPLAY "NO RECORD" END-READ
           IF B-REC (1:4) = W-G
               DISPLAY "TRANSFERRED AS IS"
           ELSE
               DISPLAY "FORMATTED"
           END-IF
           CLOSE B
           STOP RUN.
