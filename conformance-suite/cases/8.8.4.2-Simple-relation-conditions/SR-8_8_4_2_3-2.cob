      *>--- conformance-case
      *> id: SR-8_8_4_2_3-2
      *> rules: [SR-8.8.4.2.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.3 SR2 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ALPHA   PIC A(3) VALUE "ABC".
       01 A-ANUM    PIC X(5) VALUE "ABC".
       01 A-NUM     PIC 9(3) VALUE 123.
       01 A-NUM2    PIC S9(3) VALUE -5.
       01 A-NAT     PIC N(3) VALUE N"XYZ".
       01 A-NAT2    PIC N(3) VALUE N"XYZ".
       01 IDX-ITEM  USAGE INDEX.
       01 TBL.
          05 ELT    PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
           IF A-ALPHA = A-ANUM
              DISPLAY "ALPHA EQ ANUM"
           ELSE
              DISPLAY "ALPHA NE ANUM"
           END-IF
           IF A-NUM2 < A-NUM
              DISPLAY "NUM2 LT NUM"
           ELSE
              DISPLAY "NUM2 NOT LT NUM"
           END-IF
           IF A-NAT = A-NAT2
              DISPLAY "NAT EQ NAT2"
           ELSE
              DISPLAY "NAT NE NAT2"
           END-IF
           SET IX TO 3
           SET IDX-ITEM TO IX
           IF IDX-ITEM = IX
              DISPLAY "INDEX EQ"
           ELSE
              DISPLAY "INDEX NE"
           END-IF
           STOP RUN.
