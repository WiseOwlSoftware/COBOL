      *>--- conformance-case
      *> id: pb7874_sync_group_of_bit_items
      *> rules: [GR-13.18.55.4-1, GR-13.18.55.4-2, GR-8.5.1.6.3-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB7874. §2023:13.18.55.4 GR1: on a group the clause
      *> "is treated as though it had instead been separately specified
      *> for each of the subordinate elementary items", so by GR2 each
      *> bit item of the group has a byte of its own. S1 is an
      *> alphanumeric group of two bit items (2 bytes), S2 a bit group
      *> of two (16 boolean positions, GR2 a), and S3 the bit item
      *> after it (the next byte): 5 bytes. T1, a strong type whose
      *> second item has the clause, is 2 bytes. The control P is the
      *> first group without the clause: 1 byte. The clause on a group
      *> is a 2023 form (§2023:E.3.2 item 6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7874C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  S1 SYNC.
               10  A1 PIC 1 USAGE BIT.
               10  A2 PIC 1 USAGE BIT.
           05  S2 GROUP-USAGE BIT SYNC.
               10  A3 PIC 1.
               10  A4 PIC 1.
           05  S3 PIC 1 USAGE BIT.
       01  P.
           05  P1.
               10  A5 PIC 1 USAGE BIT.
               10  A6 PIC 1 USAGE BIT.
       01  T1 TYPEDEF STRONG.
           05  A7 PIC 1 USAGE BIT.
           05  A8 PIC 1 USAGE BIT SYNC.
       01  Q TYPE T1.
       01  L PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BYTE-LENGTH(G) TO L.
           DISPLAY "G=" L.
           MOVE FUNCTION BYTE-LENGTH(S1) TO L.
           DISPLAY "S1=" L.
           MOVE FUNCTION LENGTH(S2) TO L.
           DISPLAY "S2=" L.
           MOVE FUNCTION BYTE-LENGTH(P) TO L.
           DISPLAY "P=" L.
           MOVE FUNCTION BYTE-LENGTH(Q) TO L.
           DISPLAY "Q=" L.
           STOP RUN.
