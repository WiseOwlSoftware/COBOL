      *>--- conformance-case
      *> id: implicit_filler_of_bit_items
      *> rules: [GR-8.5.1.6.1-p1, GR-8.5.1.6.3-p4,
      *>    2014-GR-8.5.1.5.1-p1, 2014-GR-8.5.1.5.3-p4,
      *>    2002-GR-8.5.1.5.1-p1, 2002-GR-8.5.1.5.3-p4,
      *>    2002-GR-8.5.1.5.3-p1, 2014-GR-8.5.1.5.3-p1,
      *>    GR-8.5.1.6.3-p1, 2002-GR-8.5.1.5.3-p2,
      *>    2014-GR-8.5.1.5.3-p2, GR-8.5.1.6.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.1 p1 (§2014:8.5.1.5.1, §2002:8.5.1.5.1):
      *> "Alignment of alphanumeric groups and of data items of usage
      *> display is at a natural alphanumeric character boundary and is
      *> coincident with a byte boundary in the architecture of the
      *> processor." §2023:8.5.1.6.3 p4 (§2014:8.5.1.5.3,
      *> §2002:8.5.1.5.3): filler bit positions follow a bit item in an
      *> alphanumeric, a strongly-typed or a bit group "as needed to
      *> advance alignment to a required natural boundary for the next
      *> item within that group", and the last bit item of a record "as
      *> needed to increase the number of bits to fill an integral
      *> number of characters".
      *> GA and GS: three bits and filler, one character, three bits
      *> and filler, one character: 4 bytes; without filler the bits
      *> and characters fill 3. GG: an alphanumeric group after three
      *> bits begins the next byte: 2 bytes, not 1. GB: the ALIGNED
      *> item of a bit group begins the next byte: 2 bytes, not 1. GR:
      *> the filler after its three bits belongs to the record, so the
      *> character moved to the record is held whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GA.
           05  A1 PIC 1(3) USAGE BIT.
           05  A2 PIC X.
           05  A3 PIC 1(3) USAGE BIT.
           05  A4 PIC X.
       01  TS TYPEDEF STRONG.
           05  S1 PIC 1(3) USAGE BIT.
           05  S2 PIC X.
           05  S3 PIC 1(3) USAGE BIT.
           05  S4 PIC X.
       01  GS TYPE TS.
       01  GG.
           05  G1 PIC 1(3) USAGE BIT.
           05  G2.
               10  G3 PIC 1(3) USAGE BIT.
       01  GB GROUP-USAGE BIT.
           05  B1 PIC 1(3).
           05  B2 PIC 1(3) ALIGNED.
       01  GR.
           05  R1 PIC 1(3) USAGE BIT.
       01  N  PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH (GA) TO N
           DISPLAY "ALPHANUMERIC GROUP" N
           MOVE FUNCTION BYTE-LENGTH (GS) TO N
           DISPLAY "STRONGLY-TYPED GROUP" N
           MOVE FUNCTION BYTE-LENGTH (GG) TO N
           DISPLAY "GROUP AFTER BITS" N
           MOVE FUNCTION BYTE-LENGTH (GB) TO N
           DISPLAY "BIT GROUP" N
           MOVE "A" TO GR
           IF GR = "A"
               DISPLAY "RECORD A"
           ELSE
               DISPLAY "RECORD CUT SHORT"
           END-IF
           STOP RUN.
