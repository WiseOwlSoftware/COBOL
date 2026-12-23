      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_2-p1-2
      *> rules: [2002-GR-8.5.1.5.2-p1, 2014-GR-8.5.1.5.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.2 p1 with docs/conformance DOC-A.1-197 (every
      *> byte position is a natural national character boundary): a
      *> national item after a bit item starts at the next byte
      *> boundary, never inside a byte, and a national item after one
      *> alphanumeric character needs no slack.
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
