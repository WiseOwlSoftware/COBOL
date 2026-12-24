*>--- conformance-case
*> id: pb9142-same-as-aligned-item-of-bit-group
*> rules: [SR-13.18.1.3-1, 2014-SR-13.18.1.2-1, GR-13.18.49.4-1,
*>    2014-GR-13.18.49.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.1.3 SR1 (2002: 13.16.1.2, 2014: 13.18.1.2): "The
      *> ALIGNED clause may be specified only for a bit group item or an
      *> elementary bit data item." E is a bit data item because its group
      *> has the GROUP-USAGE BIT clause. The SAME AS clause codes E's
      *> description at S (13.18.49.4 GR1), and that clause reaches the
      *> subject only when it is a group item (GR4), so S has the usage
      *> DISPLAY and the ALIGNED clause.
      *> Control: pb9142_same_as_clauses_that_travel.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9142A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 E PIC 1(4) ALIGNED.
       01 S SAME AS E.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
