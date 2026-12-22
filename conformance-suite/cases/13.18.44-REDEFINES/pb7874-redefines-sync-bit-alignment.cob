      *>--- conformance-case
      *> id: pb7874-redefines-sync-bit-alignment
      *> rules: [SR-13.18.44.3-15, 2002-SR-13.16.42.2-15,
      *>     2014-SR-13.18.44.2-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7874. §2023:13.18.44.3 SR15 (§2002:13.16.42.2 SR15,
      *> §2014:13.18.44.2 SR15): "The description of the subject of the
      *> entry shall be such that its required alignment is the same as
      *> the alignment of the data item referenced by data-name-2." A
      *> is the second bit of a byte and B, with the SYNCHRONIZED
      *> clause, is aligned at a byte (§2023:13.18.55.4 GR2): REFUSED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7874D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  P PIC 1 USAGE BIT.
           05  A PIC 1 USAGE BIT.
           05  B REDEFINES A PIC 1 USAGE BIT SYNC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE B"1" TO B.
           DISPLAY A.
           STOP RUN.
