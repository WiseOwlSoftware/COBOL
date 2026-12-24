      *>--- conformance-case
      *> id: GR-8_8_4_2_9-p2
      *> rules: [GR-8.8.4.2.9-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.9. The locale collation and the standard
      *> comparison order the same operands differently, the mixed
      *> alphanumeric and national pair included. An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS LOC-N.
       SPECIAL-NAMES.
           ALPHABET LOC-N FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(5) VALUE N"apple".
       01 N2 PIC N(5) VALUE N"Zebra".
       01 X1 PIC X(5) VALUE "apple".
       PROCEDURE DIVISION.
       MAIN.
           IF N1 < N2 DISPLAY "NN LESS"
           ELSE DISPLAY "NN NOT LESS" END-IF.
      *> an alphanumeric operand is converted to national first
           IF X1 < N2 DISPLAY "XN LESS"
           ELSE DISPLAY "XN NOT LESS" END-IF.
           CALL "NATSTD".
           STOP RUN.
       END PROGRAM NATLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATSTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(5) VALUE N"apple".
       01 N2 PIC N(5) VALUE N"Zebra".
       PROCEDURE DIVISION.
       MAIN.
      *> no locale: standard comparison, code order
           IF N1 < N2 DISPLAY "STD LESS"
           ELSE DISPLAY "STD NOT LESS" END-IF.
           GOBACK.
       END PROGRAM NATSTD.
