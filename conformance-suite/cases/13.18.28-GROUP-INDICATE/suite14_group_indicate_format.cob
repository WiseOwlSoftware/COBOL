      *>--- conformance-case
      *> id: suite14_group_indicate_format
      *> rules: [FMT-13.18.28.2, 2014-FMT-13.18.28.1,
      *>    2002-FMT-13.16.26.1, 2002-SR-13.16.26.2-1, SR-13.18.28.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.28.1: the general format is GROUP INDICATE with
      *> GROUP alone underlined, so INDICATE is an optional word
      *> (§2014:5.2.2).
      *> Both spellings, each with a SOURCE clause and with a VALUE
      *> clause (§2014:13.18.28.2 SR1). Each item shares its line with
      *> an item that is always present, so each GENERATE takes one
      *> line whether or not the item is printed, and LINE-COUNTER
      *> shows it. What the report file holds is not read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GIFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s14gifmt.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-KEY  PIC X VALUE "A".
       01  E-LC   PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2.
       01  DA TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X SOURCE W-KEY GROUP INDICATE.
           05  COLUMN 3 PIC X SOURCE W-KEY GROUP.
           05  COLUMN 5 PIC X VALUE "C" GROUP INDICATE.
           05  COLUMN 7 PIC X VALUE "D" GROUP.
           05  COLUMN 9 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DA
           MOVE LINE-COUNTER TO E-LC
           DISPLAY "LINE " E-LC
           GENERATE DA
           MOVE LINE-COUNTER TO E-LC
           DISPLAY "LINE " E-LC
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
