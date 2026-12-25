      *>--- conformance-case
      *> id: suite14-move-alphanumeric-to-typed-group
      *> rules: [2002-SR-14.8.24.2-8, 2014-SR-14.9.24.2-10,
      *>    SR-14.9.25.3-10, 2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2,
      *>    SR-14.9.25.3-2, GR-8.5.3.1-p3, GR-8.5.2.1-p2,
      *>    2014-GR-8.5.3-p3, 2002-GR-8.5.3-p3, 2002-GR-8.5.3.2-p1,
      *>    2014-GR-8.5.3.2-p1, GR-8.5.3.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The MOVE
      *>    violates syntax rule 2 of the statement"}
      *> control: suite14_move_table_type_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.2 SR10: "table 17, Validity of types of MOVE
      *> statements, specifies the validity of the move."
      *> §2002:14.8.24.2 SR8 and §2023:14.9.25.3 SR10 print the same
      *> cells.
      *> Row Alphanumeric, column Type-name: No. The receiver is a
      *> strongly-typed group item, and §2014:14.9.24.2 SR2 asks that
      *> identifier-1 "be described as a group item of the same type".
      *> T-RCV is strongly typed by its TYPE clause (§2023:8.5.3.1):
      *> its type declaration has the STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCC50011.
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
       01 PAIR-T TYPEDEF STRONG.
          05 P1 PIC X(2).
          05 P2 PIC 9(2).
       01 T-SND TYPE PAIR-T.
       01 T-RCV TYPE PAIR-T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO P1 OF T-SND
           MOVE 34 TO P2 OF T-SND
           MOVE "ZZ" TO P1 OF T-RCV
           MOVE 0 TO P2 OF T-RCV
<<         MOVE X-SND TO T-RCV
           IF P2 OF T-RCV = 34
              DISPLAY "[" P1 OF T-RCV "]"
           END-IF
           STOP RUN.
