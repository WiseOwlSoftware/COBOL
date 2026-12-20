      *>--- conformance-case
      *> id: pb7235-numeric-packed-sign-and-range
      *> rules: [GR-8.8.4.4.4-3, DOC-A.1-215]
      *> accept: {from: 2002}
      *> requires: [A.3-23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: which PACKED-DECIMAL sign half-bytes are valid in
      *> signed and unsigned items is the implementor's representation
      *> (§2023:13.18.60.4 GR11).
      *> ISO §2023:8.8.4.4.4 GR3 n) 1. c.: NUMERIC over a numeric item
      *> that is not display, national or floating-point "is true if the
      *> content ... consists entirely of a valid representation for the
      *> usage and, if a PICTURE clause is specified, the numeric value is
      *> within the range of values implied by the PICTURE clause". A
      *> PACKED-DECIMAL sign half-byte is C, D or F (DOC-A.1-215; D reads
      *> as negative), and a PICTURE with no S implies no negative value
      *> (§2023:13.18.40.4 GR14d: 'S' "indicates the presence ... of an
      *> operational sign").
      *> Expected, case by case:
      *>  1 PIC 999, X"999D": -999, outside 0 thru 999: N.
      *>  2 PIC 999, X"000D": zero, in range: Y.
      *>  3 PIC 999, X"999C": 999: Y.
      *>  4 PIC 99, X"199C": 199, outside 0 thru 99: N.
      *>  5 PIC S999, X"999D": -999: Y.
      *>  6 PIC S999, X"999F": 999: Y.
      *>  7 PIC S999, X"999A": A is no sign half-byte: N.
      *>  8 PIC S999, X"999B": N.   9 PIC S999, X"999E": N.
      *> 10 PIC S999, X"99AC": A is no digit: N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7235PK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  U3  PIC 999 PACKED-DECIMAL.
       01  B.
           05  U2  PIC 99 PACKED-DECIMAL.
       01  C.
           05  S3  PIC S999 PACKED-DECIMAL.
       PROCEDURE DIVISION.
           MOVE X"999D" TO A
           IF U3 NUMERIC DISPLAY " 1 Y" ELSE DISPLAY " 1 N" END-IF
           MOVE X"000D" TO A
           IF U3 NUMERIC DISPLAY " 2 Y" ELSE DISPLAY " 2 N" END-IF
           MOVE X"999C" TO A
           IF U3 NUMERIC DISPLAY " 3 Y" ELSE DISPLAY " 3 N" END-IF
           MOVE X"199C" TO B
           IF U2 NUMERIC DISPLAY " 4 Y" ELSE DISPLAY " 4 N" END-IF
           MOVE X"999D" TO C
           IF S3 NUMERIC DISPLAY " 5 Y" ELSE DISPLAY " 5 N" END-IF
           MOVE X"999F" TO C
           IF S3 NUMERIC DISPLAY " 6 Y" ELSE DISPLAY " 6 N" END-IF
           MOVE X"999A" TO C
           IF S3 NUMERIC DISPLAY " 7 Y" ELSE DISPLAY " 7 N" END-IF
           MOVE X"999B" TO C
           IF S3 NUMERIC DISPLAY " 8 Y" ELSE DISPLAY " 8 N" END-IF
           MOVE X"999E" TO C
           IF S3 NUMERIC DISPLAY " 9 Y" ELSE DISPLAY " 9 N" END-IF
           MOVE X"99AC" TO C
           IF S3 NUMERIC DISPLAY "10 Y" ELSE DISPLAY "10 N" END-IF
           STOP RUN.
