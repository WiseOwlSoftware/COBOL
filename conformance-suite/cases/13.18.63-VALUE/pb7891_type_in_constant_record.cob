      *>--- conformance-case
      *> id: pb7891_type_in_constant_record
      *> rules: [SR-13.18.63.3-25, 2014-SR-13.18.63.2-9,
      *>    GR-13.18.57.4-1, 2014-GR-13.18.57.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891, the legal neighbour: the constant record takes
      *> its content from the VALUE clauses of format 1 that the type
      *> brings in; the condition-name of the same type stands in an
      *> ordinary record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 Y PIC X VALUE "A".
       01 U TYPEDEF.
          05 Z PIC X VALUE "B".
             88 Z-B VALUE "B".
       01 R CONSTANT RECORD.
          05 C TYPE T.
       01 Q TYPE U.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" Y "][" Z "]"
           IF Z-B DISPLAY "Z-B" END-IF
           STOP RUN.
