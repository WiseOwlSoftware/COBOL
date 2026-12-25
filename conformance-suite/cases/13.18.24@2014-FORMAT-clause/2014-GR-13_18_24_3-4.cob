      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-4
      *> rules: [2014-GR-13.18.24.3-4, 2014-GR-9.1.1-p6]
      *> accept: [2014]
      *> requires: [A.1-84, A.4.8]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> §2014:13.18.24.3 GR4 (FORMAT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> CHARACTER alone selects each class of the list: the medium,
      *> read without the FORMAT clause, holds the formatted text; a
      *> READ with the clause restores every item.
      *> NOT PORTABLE: the text on the medium is WiseOwl's own. By
      *> §2014:13.18.24.3 GR10 the implementor specifies it, and it "may
      *> be the same as internal representation". What every
      *> implementation shows of GR4 is in the test
      *> suite23_format_every_class_and_the_record_area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4CLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d4cls.dat" ORGANIZATION SEQUENTIAL.
           SELECT G ASSIGN TO "d4cls.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC.
           05 F-ALPHA PIC A(3).
           05 F-ALNUM PIC X(3).
           05 F-BOOL  PIC 1(4) USAGE DISPLAY.
           05 F-NEG   PIC S9(3).
           05 F-POS   PIC S9(3).
           05 F-NAT   PIC N(2).
           05 F-NNUM  PIC S9(3) USAGE NATIONAL.
       FD  G RECORD VARYING FROM 1 TO 80 CHARACTERS.
       01  G-REC.
           05 G-TEXT  PIC X(18).
           05 G-NAT   PIC N(6).
       WORKING-STORAGE SECTION.
       01  G-NAT-E PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "ABC" TO F-ALPHA
           MOVE "X1-" TO F-ALNUM
           MOVE B"1010" TO F-BOOL
           MOVE -12 TO F-NEG
           MOVE 34 TO F-POS
           MOVE N"no" TO F-NAT
           MOVE -56 TO F-NNUM
           WRITE F-REC
           CLOSE F
           OPEN INPUT G
           READ G
           DISPLAY "[" G-TEXT "]"
           IF G-NAT = N"no-056"
               MOVE "no-056" TO G-NAT-E
           ELSE
               MOVE ALL "?" TO G-NAT-E
           END-IF
           DISPLAY "[" G-NAT-E "]"
           CLOSE G
           OPEN INPUT F
           INITIALIZE F-REC
           READ F
           IF F-ALPHA = "ABC" AND F-ALNUM = "X1-"
                   AND F-BOOL = B"1010" AND F-NEG = -12
                   AND F-POS = 34 AND F-NAT = N"no" AND F-NNUM = -56
               DISPLAY "RESTORED"
           ELSE
               DISPLAY "WRONG"
           END-IF
           CLOSE F
           STOP RUN.
