      *>--- conformance-case
      *> id: suite02_records_of_a_communication_entry
      *> rules: [2002-GR-13.16.31.3-3, 2002-GR-13.16.61-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.3 GR3: several level 1 entries under one
      *> level indicator (here CD) are descriptions of the same
      *> storage. §2002:13.16.61: the VALUE clause specifies the
      *> initial value of an item of the communication section. R1
      *> has its values when the program starts, and R2 shows and
      *> changes the same characters. A compiler with separate
      *> storage shows no ABCD in R2, and one that ignores VALUE in
      *> this section shows other characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CDR.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  C-OUT FOR OUTPUT.
       01  R1.
           05  R1-A PIC X(2) VALUE "AB".
           05  R1-B PIC X(21) VALUE "CD".
       01  R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" R1-A R1-B "][" R2 "]"
           MOVE "WXYZ" TO R2
           DISPLAY "[" R1-A "][" R1-B "]"
           STOP RUN.
