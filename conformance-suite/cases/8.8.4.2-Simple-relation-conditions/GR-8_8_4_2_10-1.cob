      *>--- conformance-case
      *> id: GR-8_8_4_2_10-1
      *> rules: [GR-8.8.4.2.10-1]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.10 GR1: national operands of equal length are
      *> compared character by character from the high-order end; the
      *> first pair of unequal characters decides by the national
      *> collating sequence, in which Q is before P here. PQ and QP:
      *> the first pair, P and Q, makes PQ the greater, whatever the
      *> second is (lines 1 and 2). PP and PQ: the first pair is equal,
      *> the second decides (lines 3 and 5). PQ and PQ are equal in all
      *> pairs (line 4). "Two zero-length operands are equal" (line 6).
      *> Fails if another pair decides, if the alphabet is not used, or
      *> if two zero-length operands are unequal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NA.
       SPECIAL-NAMES.
           ALPHABET NA FOR NATIONAL IS N"QP".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PQ PIC N(2) VALUE N"PQ".
       01  QP PIC N(2) VALUE N"QP".
       01  PP PIC N(2) VALUE N"PP".
       01  P2 PIC N(2) VALUE N"PQ".
       01  Z1 PIC N DYNAMIC LENGTH.
       01  Z2 PIC N DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           IF PQ > QP DISPLAY "1 GREATER"
           ELSE DISPLAY "1 NOT GREATER" END-IF
           IF QP < PQ DISPLAY "2 LESS"
           ELSE DISPLAY "2 NOT LESS" END-IF
           IF PP > PQ DISPLAY "3 GREATER"
           ELSE DISPLAY "3 NOT GREATER" END-IF
           IF PQ = P2 DISPLAY "4 EQUAL"
           ELSE DISPLAY "4 UNEQUAL" END-IF
           IF PQ = PP DISPLAY "5 EQUAL"
           ELSE DISPLAY "5 UNEQUAL" END-IF
           IF Z1 = Z2 DISPLAY "6 EQUAL"
           ELSE DISPLAY "6 UNEQUAL" END-IF
           STOP RUN.
