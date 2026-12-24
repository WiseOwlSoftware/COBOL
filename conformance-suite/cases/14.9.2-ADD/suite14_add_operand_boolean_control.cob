      *>--- conformance-case
      *> id: suite14_add_operand_boolean_control
      *> rules: [2002-SR-14.8.2.2-2, 2014-SR-14.9.2.2-2,
      *>    SR-14.9.2.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.2.2 SR2 (§2002:14.8.2.2 SR2 in the same words,
      *> §2023:14.9.2.3 SR2): "Identifier-1 and identifier-2 shall
      *> reference a numeric data item."
      *> The control of the refused boolean and object operands: the
      *> one ADD names two numeric items. 12 + 30 = 42.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WE22B7B6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1     PIC 9(3)     VALUE 12.
       01 N2     PIC 9(3)     VALUE 30.
       01 ED     PIC ZZ9.
       01 AL     PIC A(3)     VALUE "ABC".
       01 AN     PIC X(3)     VALUE "123".
       01 ANE    PIC XBX      VALUE "1 2".
       01 NA     PIC N(3)     VALUE N"123".
       01 NAE    PIC NBN      VALUE N"1 2".
       01 NE     PIC ZZ9      VALUE " 12".
       01 IX     USAGE INDEX.
       01 PT     USAGE POINTER.
       01 PP     USAGE PROGRAM-POINTER.
       01 GR.
          05 G1  PIC 9(3)     VALUE 1.
       01 BO     PIC 1(3)     VALUE B"101".
       01 OB     USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD N1 TO N2
           MOVE N2 TO ED
           DISPLAY "N2=" ED
           STOP RUN.
