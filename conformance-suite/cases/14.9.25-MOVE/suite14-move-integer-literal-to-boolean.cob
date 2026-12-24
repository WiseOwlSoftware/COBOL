      *>--- conformance-case
      *> id: suite14-move-integer-literal-to-boolean
      *> rules: [2002-SR-14.8.24.2-8, 2014-SR-14.9.24.2-10,
      *>    SR-14.9.25.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_move_table_boolean_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.2 SR10: "table 17, Validity of types of MOVE
      *> statements, specifies the validity of the move."
      *> §2002:14.8.24.2 SR8 and §2023:14.9.25.3 SR10 print the same
      *> cells.
      *> §2014:14.9.24.3 GR7: "Alphanumeric, boolean, national, and
      *> numeric literals belong to the categories alphanumeric,
      *> boolean, national, and numeric, respectively."
      *> Row Numeric, Integer, column Boolean: "No".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WE7B61DA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-SND  PIC A(3)     VALUE "ABC".
       01 X-SND  PIC X(3)     VALUE "101".
       01 AE-SND PIC XBX      VALUE "A B".
       01 N-SND  PIC N(3)     VALUE N"123".
       01 NE-SND PIC NBN      VALUE N"C D".
       01 I-SND  PIC 9(3)     VALUE 123.
       01 V-SND  PIC 9(2)V9   VALUE 12.5.
       01 ED-SND PIC ZZ9.9    VALUE " 12.5".
       01 A-RCV  PIC A(3).
       01 X-RCV  PIC X(5)     VALUE "?????".
       01 AE-RCV PIC XXBX.
       01 N-RCV  PIC N(5).
       01 NE-RCV PIC NNBN.
       01 I-RCV  PIC 9(3).
       01 ED-RCV PIC ZZ9.9.
       01 B-SND  PIC 1(3)     VALUE B"110".
       01 B-RCV  PIC 1(3).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE 101 TO B-RCV
           IF B-RCV = B"101" DISPLAY "MOVED" ELSE DISPLAY "OTHER"
           END-IF
           STOP RUN.
