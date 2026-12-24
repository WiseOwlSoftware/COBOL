      *>--- conformance-case
      *> id: suite14_source_fixed_length_group
      *> rules: [SR-13.18.53.3-8, 2014-SR-13.18.53.2-8]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.53.2 SR8: "Identifier-1 shall not reference a
      *> variable-length group." Such a group "has at least one
      *> dynamic-length elementary item or dynamic-capacity table as a
      *> subordinate item. All other group items are referred to as
      *> fixed-length groups" (§2014:8.5.1.9).
      *> The legal side: G1 is a group of elementary items and G2 a
      *> group with an occurs-depending table, a fixed-length group
      *> too. Each is the source of an alphanumeric printable item, one
      *> line for each GENERATE. LINE-COUNTER shows the line; the
      *> report file is not read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SRCFG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s14srcfg.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  G1.
           05  G1A PIC X(2) VALUE "AB".
           05  G1B PIC 9(2) VALUE 12.
       01  G2.
           05  N PIC 9 VALUE 2.
           05  T PIC X VALUE "T" OCCURS 1 TO 3 TIMES
               DEPENDING ON N.
       01  E-LC PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3.
       01  DA TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) SOURCE IS G1.
           05  COLUMN 10 PIC X(4) SOURCE IS G2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DA
           MOVE LINE-COUNTER TO E-LC
           DISPLAY "LINE " E-LC
           MOVE 3 TO N
           GENERATE DA
           MOVE LINE-COUNTER TO E-LC
           DISPLAY "LINE " E-LC
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
