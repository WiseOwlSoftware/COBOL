      *>--- conformance-case
      *> id: pb8122_compute_boolean_order
      *> rules: [GR-14.7.7-4, 2002-GR-14.6.6-4, 2014-GR-14.7.6-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8122. ISO 14.7.7 GR4b (2002 14.6.6 GR4b, 2014
      *> 14.7.6 GR4b): "Item identification for the receiving data
      *> items is done as each data item is accessed", in the
      *> left-to-right order, and COMPUTE of a boolean is an
      *> arithmetic statement. f(B"1") is 2 and f(B"0") is 3. A:
      *> E1(1) becomes 1, then E1(2). B: the value B-NOT E1(2) is 0
      *> for both; E1(1) becomes 0, then f gives 3, so E1(2) stays 1.
      *> C: E1(1) becomes 1 and the reference modifier of W is 2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8122BN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P PIC 1.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = B"1" MOVE 2 TO L-N ELSE MOVE 3 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8122BN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8122CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8122BN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC 1 OCCURS 3 VALUE B"0".
       01 ONE PIC 1 VALUE B"1".
       01 W PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
           COMPUTE E1(1) E1(PB8122BN(E1(1))) = ONE
           DISPLAY "A=" E1(1) E1(2) E1(3)
           COMPUTE E1(1) E1(PB8122BN(E1(1))) = B-NOT E1(2)
           DISPLAY "B=" E1(1) E1(2) E1(3)
           COMPUTE E1(1) W(PB8122BN(E1(1)):1) = ONE
           DISPLAY "C=" E1(1) E1(2) E1(3) " " W
           STOP RUN.
       END PROGRAM PB8122CB.
