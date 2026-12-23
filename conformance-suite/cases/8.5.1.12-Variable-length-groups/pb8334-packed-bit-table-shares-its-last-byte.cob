      *>--- conformance-case
      *> id: pb8334-packed-bit-table-shares-its-last-byte
      *> rules: [GR-8.5.1.12.1-1, 2014-GR-8.5.1.9-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8334: a table of bit items whose last byte holds
      *> another item.
      *>
      *> ISO 8.5.1.12.2: tables correspond if "they occupy the same
      *> relative byte positions within their groups". 8.5.1.6.3 puts F
      *> of R at the next bit after T, bit 4 of byte 1, so byte 1 is
      *> not a position of T alone: T occupies byte 0 and a part of
      *> byte 1. The table of V occupies whole bytes. So V's table has
      *> no corresponding table (8.5.1.12.1 rule 1) and the MOVE is
      *> refused (14.9.25.3 SR9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8334R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 T PIC 1(4) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
          05 Q PIC X.
       01 R.
          05 T PIC 1(4) USAGE BIT OCCURS 3.
          05 F PIC 1(4) USAGE BIT.
          05 Q PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE V TO R.
           STOP RUN.
