      *>--- conformance-case
      *> id: pb7891_type_and_same_as_below_redefines
      *> rules: [SR-13.18.63.3-12, 2002-SR-13.16.61.2-10,
      *>    2014-SR-13.18.63.2-11, GR-13.18.57.4-1,
      *>    GR-13.18.49.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891, the legal neighbours: a type without a VALUE
      *> clause below REDEFINES, a condition-name of a type there (the
      *> rule is one of formats 1 and 2), and a type with a VALUE
      *> clause in the redefined entry.
      *> DERIVATION: B and D read the "A" of the redefined entry, so
      *> Y-A is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 Y PIC X.
             88 Y-A VALUE "A".
       01 V TYPEDEF PIC X VALUE "A".
       01 S PIC X.
       01 R.
          05 A TYPE V.
          05 B REDEFINES A.
             10 C TYPE T.
          05 D REDEFINES A.
             10 E SAME AS S.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" Y "][" E "]"
           IF Y-A DISPLAY "Y-A" END-IF
           STOP RUN.
