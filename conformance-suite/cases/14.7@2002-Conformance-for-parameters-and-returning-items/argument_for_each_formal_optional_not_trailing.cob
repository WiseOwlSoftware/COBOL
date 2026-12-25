      *>--- conformance-case
      *> id: argument_for_each_formal_optional_not_trailing
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1, SR-14.8.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of argument-left-out-optional-not-trailing:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504OPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 B PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
           CALL "M504OPCS" AS NESTED USING A B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504OPCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL X Y.
           DISPLAY Y
           EXIT PROGRAM.
       END PROGRAM M504OPCS.
       END PROGRAM M504OPC.
