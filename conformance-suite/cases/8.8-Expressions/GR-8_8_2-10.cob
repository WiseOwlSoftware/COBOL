      *>--- conformance-case
      *> id: GR-8_8_2-10
      *> rules: [GR-8.8.2-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 GR10: the length of a result is that of "the
      *> larger item referenced in that operation". A circular shift to
      *> the right brings the last digit of the result to its front and
      *> so shows where the result ends. BIG-B 0001 and SMALL-B 01,
      *> taken as 0100, give 0101 of length 4, in either order of the
      *> operands; shifted it is 1010. SMALL-B with itself gives 01 of
      *> length 2, shifted 10; its negation is 10, shifted 01. COMPUTE
      *> fills RES-B with zeros on the right.
      *> Fails if a result has the length of the smaller item, of the
      *> first item or of RES-B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG-B    PIC 1(4) VALUE B"0001".
       01 SMALL-B  PIC 1(2) VALUE B"01".
       01 RES-B    PIC 1(6).
       01 RX       PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE RES-B = (BIG-B B-OR SMALL-B) B-SHIFT-RC 1
           MOVE RES-B TO RX
           DISPLAY RX
           COMPUTE RES-B = (SMALL-B B-OR BIG-B) B-SHIFT-RC 1
           MOVE RES-B TO RX
           DISPLAY RX
           COMPUTE RES-B = (SMALL-B B-OR SMALL-B) B-SHIFT-RC 1
           MOVE RES-B TO RX
           DISPLAY RX
           COMPUTE RES-B = (B-NOT SMALL-B) B-SHIFT-RC 1
           MOVE RES-B TO RX
           DISPLAY RX
           STOP RUN.
