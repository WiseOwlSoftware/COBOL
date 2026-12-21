      *>--- conformance-case
      *> id: renames-thru-bit-items-round-trip
      *> rules: [GR-13.18.45.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.45.4 GR2: with THROUGH, data-name-1 "defines an
      *> alphanumeric group item" over the record's storage from
      *> data-name-2 through data-name-3. Same-level bit items are
      *> aligned "at the next bit position" (§2023:8.5.1.6.3), so the
      *> 4-bit B1 and B2 share storage, and the alias is that storage,
      *> whatever bits a character position holds. Every leg moves an
      *> alias, as a group move without conversion (§2023:14.9.25.4
      *> GR4), to storage of the same layout and compares the bits:
      *>   - RN over B"1010" B"0101" moved to the alias R2 of a record
      *>     of the same layout leaves C1 = B"1010" and C2 = B"0101";
      *>   - RB, B1 through X1, moved to the alias SB of a record of the
      *>     same layout, carries both bit items and X1;
      *>   - RC, X1 through X2 after the bits, is "PQR";
      *>   - a store through an alias reaches the bits: SB moved back
      *>     to RB after S1, S2 and SX change;
      *>   - RA (B1 THRU B2) and SA over equal bits compare equal.
      *> A leg fails if the alias carries a bit as a character position
      *> or gives each bit item storage of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNBITRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RECN.
          05 N1 PIC 1(4) USAGE BIT VALUE B"1010".
          05 N2 PIC 1(4) USAGE BIT VALUE B"0101".
       66 RN RENAMES N1 THRU N2.
       01 REC.
          05 B1 PIC 1(4) USAGE BIT VALUE B"0100".
          05 B2 PIC 1(4) USAGE BIT VALUE B"0001".
          05 X1 PIC X VALUE "P".
          05 X3 PIC X VALUE "Q".
          05 X2 PIC X VALUE "R".
       66 RA RENAMES B1 THRU B2.
       66 RB RENAMES B1 THRU X1.
       66 RC RENAMES X1 THRU X2.
       01 SREC.
          05 S1 PIC 1(4) USAGE BIT.
          05 S2 PIC 1(4) USAGE BIT.
          05 SX PIC X.
       66 SA RENAMES S1 THRU S2.
       66 SB RENAMES S1 THRU SX.
       01 REC2.
          05 C1 PIC 1(4) USAGE BIT.
          05 C2 PIC 1(4) USAGE BIT.
       66 R2 RENAMES C1 THRU C2.
       01 T PIC X(3).
       PROCEDURE DIVISION.
           MOVE RN TO R2
           IF C1 = B"1010" AND C2 = B"0101"
               DISPLAY "RN OK"
           ELSE
               DISPLAY "RN BAD"
           END-IF
           MOVE RB TO SB
           IF S1 = B"0100" AND S2 = B"0001" AND SX = "P"
               DISPLAY "RB OK"
           ELSE
               DISPLAY "RB BAD"
           END-IF
           MOVE RC TO T
           DISPLAY "RC " T
           MOVE B"1100" TO S1
           MOVE B"0011" TO S2
           MOVE "Z" TO SX
           MOVE SB TO RB
           IF B1 = B"1100" AND B2 = B"0011" AND X1 = "Z"
               DISPLAY "STORE OK"
           ELSE
               DISPLAY "STORE BAD"
           END-IF
           IF RA = SA
               DISPLAY "RA = SA"
           ELSE
               DISPLAY "RA NOT = SA"
           END-IF
           STOP RUN.
