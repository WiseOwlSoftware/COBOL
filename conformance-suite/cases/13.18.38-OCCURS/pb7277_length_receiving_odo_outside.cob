      *>--- conformance-case
      *> id: pb7277_length_receiving_odo_outside
      *> rules: [GR-13.18.38.4-8, RV-15.50.4-4, RV-15.14.4-2,
      *>    2014-AR-15.13.2-1, 2014-RV-15.46.3-4,
      *>    2002-RV-15.39.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7277. 15.50.4 RV4a and 15.14.4 RV2a: when argument-1
      *> "is a based item not associated with actual data or is a type
      *> declaration", its length "is determined in accordance with the
      *> rules of the OCCURS clause for a receiving data item" (2002:
      *> 15.39.3 RV4a, 15.12.3 RV2a). Those rules are 13.18.38.4 GR8, and
      *> they turn on where data-name-1 lies. GR8a, data-name-1 OUTSIDE
      *> the group: "only that part of the table area that is specified
      *> by the value of the data item referenced by data-name-1 at the
      *> start of the operation will be used", for a receiving operand
      *> as for a sending one. GR8b, data-name-1 INSIDE the group: "If
      *> the group is a receiving operand, the maximum length of the
      *> group will be used." Each line can fail by answering the
      *> maximum where GR8a gives the current extent, or the reverse.
      *>   BOUT  BASED, never associated, NN outside: 2 + NN x 3.
      *>   BIN   BASED, never associated, BI1 inside: 1 + 5 x 3 = 16.
      *>   TOUT  a type declaration, NN outside: 2 + NN x 3.
      *>   TIN   a type declaration, TI1 inside: 1 + 5 x 3 = 16.
      *> LENGTH and BYTE-LENGTH agree for these alphanumeric groups
      *> (one byte to a character position). With NN = 2: 8, 8, 16, 8,
      *> 8, 16. With NN = 4: 14, 14, 16, 14, 14, 16.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7277ODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC 9 VALUE 2.
       01 NX REDEFINES NN PIC X.
       01 BOUT BASED.
          05 BO1 PIC X(2).
          05 BOT OCCURS 1 TO 5 DEPENDING ON NN PIC X(3).
       01 BIN BASED.
          05 BI1 PIC 9.
          05 BIX OCCURS 1 TO 5 DEPENDING ON BI1 PIC X(3).
       01 TOUT TYPEDEF.
          05 TO1 PIC X(2).
          05 TOT OCCURS 1 TO 5 DEPENDING ON NN PIC X(3).
       01 TIN TYPEDEF.
          05 TI1 PIC 9.
          05 TIX OCCURS 1 TO 5 DEPENDING ON TI1 PIC X(3).
       01 L1 PIC Z9.
       01 L2 PIC Z9.
       01 L3 PIC Z9.
       01 L4 PIC Z9.
       01 L5 PIC Z9.
       01 L6 PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM SHOW-LENGTHS.
           MOVE 4 TO NN.
           PERFORM SHOW-LENGTHS.
           STOP RUN.
       SHOW-LENGTHS.
           MOVE FUNCTION LENGTH(BOUT) TO L1.
           MOVE FUNCTION BYTE-LENGTH(BOUT) TO L2.
           MOVE FUNCTION LENGTH(BIN) TO L3.
           MOVE FUNCTION LENGTH(TOUT) TO L4.
           MOVE FUNCTION BYTE-LENGTH(TOUT) TO L5.
           MOVE FUNCTION LENGTH(TIN) TO L6.
           DISPLAY "NN=" NX " BOUT=" L1 "/" L2 " BIN=" L3
               " TOUT=" L4 "/" L5 " TIN=" L6.
