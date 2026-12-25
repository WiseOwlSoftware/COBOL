      *>--- conformance-case
      *> id: pb7881_redefines_byte_order
      *> rules: [GR-13.18.44.4-2, 2014-GR-13.18.44.3-2,
      *>    GR-13.18.60.4-19, 2014-GR-13.18.60.3-18,
      *>    2014-FMT-13.18.60.1, FMT-13.18.60.2]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *>---
      *> kb/Work PB7881 - ISO 2023:13.18.44.4 GR2: the name of any
      *> entry of a redefinition "may be used to reference that storage
      *> area". F-R names the
      *> storage of F-L, so it reads F-L's bytes, 3F800000 for 1.0, in its
      *> own order (2023:13.18.60.4 GR19 b)): 0000803F, which is not 1.0.
      *> Storing 1.0 through F-R makes the bytes 0000803F, which F-L does
      *> not read as 1.0; F-S, of F-L's own order, reads what F-L reads.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7881RD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F-L USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01  F-R REDEFINES F-L
               USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       01  E-L USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01  E-S REDEFINES E-L
               USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO F-L
           IF F-L = 1 DISPLAY "F-L IS 1" END-IF
           IF F-R NOT = 1 DISPLAY "F-R IS NOT 1" END-IF
           MOVE 1 TO F-R
           IF F-R = 1 DISPLAY "F-R IS 1" END-IF
           IF F-L NOT = 1 DISPLAY "F-L IS NOT 1" END-IF
           MOVE 1 TO E-L
           IF E-S = 1 DISPLAY "E-S IS 1" END-IF
           STOP RUN.
