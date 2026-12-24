      *>--- conformance-case
      *> id: pb1054_renames_thru_binary_packed_span
      *> rules: [GR-13.18.45.4-2, 1985-GR-VI.5.11.4-1]
      *> accept: [85, 2002]
      *> requires: [2002-B.3-3, 2002-B.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The expected output reads an
      *> item whose representation the implementor specifies: "Each
      *> implementor specifies the precise effect of the USAGE IS
      *> COMPUTATIONAL clause upon the alignment and representation"
      *> (§1985:VI.5.14.4 GR4; BINARY GR3 and PACKED-DECIMAL GR9 say
      *> the same), and the bytes it shows are read through another
      *> description of the same storage, or copied with no conversion.
      *> the expected output reads a signed item whose SIGN clause is
      *> absent or not SEPARATE: "the implementor will define the
      *> position and representation of the operational sign"
      *> (§1985:VI.5.12.4 GR4), so what a DISPLAY, a REDEFINES view or
      *> a byte copy shows of it is the implementor's. No portable
      *> program observes the expected lines, so the test stays out of
      *> the portable suite and WiseOwl alone runs it.
      *> kb/Work PB1054 - a RENAMES ... THROUGH alias over a span holding BINARY and
      *> PACKED-DECIMAL members. ISO 13.18.45.4 GR2: "data-name-1 defines an
      *> alphanumeric group item that includes all elementary items starting with
      *> data-name-2 ... and concluding with data-name-3", so RN is the 7-byte
      *> storage area RA RB RP RC: two characters, the 2 bytes of the binary item,
      *> the 2 bytes of the packed item, one character. Sending RN moves those
      *> bytes; receiving into RN stores bytes that each renamed item then reads
      *> as its own usage (13.18.45.3 SR8 bars only class object, message-tag
      *> and pointer members, variable-length items and occurs-depending tables).
      *> R2 has the same layout, so a byte-for-byte round trip through SAVE shows
      *> the alias carries the binary and packed bytes in both directions.
      *> MEASURED BEFORE THE FIX: the span was DEFERRED - a COBOL1756 warning
      *> and NotImplementedCobolFeatureException at run time - for every member
      *> that was not usage display or national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1054SPAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 RA PIC X(2) VALUE "AB".
          05 RB PIC 9(4) BINARY VALUE 12.
          05 RP PIC S9(3) PACKED-DECIMAL VALUE -5.
          05 RC PIC X VALUE "C".
       66 RN RENAMES RA THRU RC.
       66 RM RENAMES RA THRU RB.
       01 R2.
          05 R2A PIC X(2).
          05 R2B PIC 9(4) BINARY.
          05 R2P PIC S9(3) PACKED-DECIMAL.
          05 R2C PIC X.
       01 SAVE PIC X(7).
       01 OK1 PIC X.
       01  R2B-E PIC ZZZ9.
       01  R2P-E PIC +999.
       01  RB-E PIC ZZZ9.
       01  RP-E PIC +999.
       PROCEDURE DIVISION.
       MAIN.
      *> 1 - sending: the alias's bytes land in R2 and read back by usage.
           MOVE RN TO SAVE.
           MOVE SAVE TO R2.
           MOVE R2B TO R2B-E
           MOVE R2P TO R2P-E
           DISPLAY "SENT=" R2A " " R2B-E " " R2P-E " " R2C.
           IF RN = SAVE DISPLAY "EQUAL" ELSE DISPLAY "DIFFERENT".
      *> 2 - receiving: bytes stored through the alias read back by usage.
           MOVE "XY" TO R2A.
           MOVE 345 TO R2B.
           MOVE -77 TO R2P.
           MOVE "Z" TO R2C.
           MOVE R2 TO SAVE.
           MOVE SAVE TO RN.
           MOVE RB TO RB-E
           MOVE RP TO RP-E
           DISPLAY "RECEIVED=" RA " " RB-E " " RP-E " " RC.
      *> 3 - the alias as one receiver of several (kb/Work PB70's receiver
      *> list - it used to be the negative that pinned this span as deferred):
      *> "X" fills the 4-byte group RM with "X" and three spaces, so RB's two
      *> binary bytes are X"2020", the value 8224.
           MOVE "X" TO OK1 RM.
           MOVE RB TO RB-E
           DISPLAY "LIST=" OK1 " " RA " " RB-E.
           STOP RUN.
