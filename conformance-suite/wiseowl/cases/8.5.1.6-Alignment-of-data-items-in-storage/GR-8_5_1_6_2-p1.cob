      *>--- conformance-case
      *> id: GR-8_5_1_6_2-p1
      *> rules: [GR-8.5.1.6.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.2. A national item after a bit item begins at the next byte
      *> boundary, which the architecture of the implementation decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATBND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-BITS-NAT.
          05 B1 PIC 1(3) USAGE BIT.
          05 N1 PIC N.
          05 B2 PIC 1(3) USAGE BIT.
          05 N2 PIC N.
       01 LEN-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(G-BITS-NAT) TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
