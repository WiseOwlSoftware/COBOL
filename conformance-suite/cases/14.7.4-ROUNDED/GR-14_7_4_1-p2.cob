      *>--- conformance-case
      *> id: GR-14_7_4_1-p2
      *> rules: [GR-14.7.4.1-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.4.1 (GR-14.7.4.1-p2): "When the low-order integer
      *> positions in a resultant identifier are represented by the
      *> symbol P in the picture ..."
      *> A receiver with trailing P rounds or truncates at its
      *> rightmost stored position: another position prints another
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 99PP.
       01 S PIC S9PPP.
       01 E PIC ZZZ9.
       01 T PIC -(5)9.
       PROCEDURE DIVISION.
       M-P.
           COMPUTE R = 1250
           MOVE R TO E
           DISPLAY "T=" E
           COMPUTE R ROUNDED = 1250
           MOVE R TO E
           DISPLAY "R=" E
           COMPUTE R ROUNDED = 1249.99
           MOVE R TO E
           DISPLAY "D=" E
           ADD 1199 TO R GIVING R ROUNDED MODE IS TOWARD-GREATER
           MOVE R TO E
           DISPLAY "G=" E
           COMPUTE S ROUNDED = -2500
           MOVE S TO T
           DISPLAY "N=" T
           COMPUTE S ROUNDED MODE IS NEAREST-EVEN = 2500
           MOVE S TO T
           DISPLAY "V=" T
           STOP RUN.
