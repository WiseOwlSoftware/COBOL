      *>--- conformance-case
      *> id: pb8333-bit-table-inside-a-byte
      *> rules: [GR-8.5.1.12.1-1, 2014-GR-8.5.1.9-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8333: a table of bit items that does not start at a
      *> byte.
      *>
      *> ISO 8.5.1.12.2: tables correspond if "they occupy the same
      *> relative byte positions within their groups". 8.5.1.6.3 starts
      *> T of R at the next bit after A, bit 4 of byte 0. X of V is
      *> byte 0 and its table starts at byte 1. So V's table has no
      *> corresponding table (8.5.1.12.1 rule 1) and the MOVE is
      *> refused (14.9.25.3 SR9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8333R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 X PIC X.
          05 T PIC 1(8) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
       01 R.
          05 A PIC 1(4) USAGE BIT.
          05 T PIC 1(8) USAGE BIT OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE V TO R.
           STOP RUN.
