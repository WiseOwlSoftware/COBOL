      *>--- conformance-case
      *> id: format_character_leaves_binary_and_bit_items
      *> rules: [GR-13.18.24.4-4, 2014-GR-13.18.24.3-4,
      *>    2002-GR-13.16.22.3-4, GR-13.18.24.4-7,
      *>    2014-GR-13.18.24.3-7, 2002-GR-13.16.22.3-7]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.3-15, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR4 (§2014:13.18.24.3 GR4, §2002:13.16.22.3
      *> GR4): of the numeric and boolean items FORMAT CHARACTER
      *> selects those of "class boolean with usage display", "class
      *> numeric with usage display" and "class numeric with usage
      *> national". GR7: "If a data item is not selected for
      *> formatting, it is transferred as is with no conversion or
      *> formatting taking place." F-B has usage binary and F-1 usage
      *> bit, so the file without the FORMAT clause reads the record as
      *> it is in working-storage.
      *> A compiler that formats every numeric or every boolean item
      *> writes digits with a sign, or boolean characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTCHLV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fmtchlv.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "fmtchlv.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC.
           05  F-B PIC S9(4) USAGE BINARY.
           05  F-1 PIC 1(8) USAGE BIT.
       FD  B RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
       01  B-REC PIC X(100).
       WORKING-STORAGE SECTION.
       01  W-G.
           05  W-B PIC S9(4) USAGE BINARY VALUE -12.
           05  W-1 PIC 1(8) USAGE BIT VALUE B"10110010".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE W-B TO F-B
           MOVE W-1 TO F-1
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
