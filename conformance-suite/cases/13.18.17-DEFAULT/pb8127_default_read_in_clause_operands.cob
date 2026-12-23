      *>--- conformance-case
      *> id: pb8127_default_read_in_clause_operands
      *> rules: [GR-13.18.17.4-1, 2002-GR-13.16.16.3-1,
      *>    2014-GR-13.18.17.3-1, GR-14.9.50.4-6, 2002-GR-14.8.46.3-6,
      *>    2014-GR-14.9.46.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8127. ISO 13.18.17.4 GR1 (2002 13.16.16.3 GR1,
      *> 2014 13.18.17.3 GR1): where format validation establishes a
      *> default value, "any subsequent reference to that data item
      *> during the execution of the current VALIDATE statement uses
      *> the default value rather than the actual content of the
      *> item". A subscript or a reference modifier in a DESTINATION
      *> or VALIDATE-STATUS identifier is such a reference. In the
      *> second statement A is "X", so it reads 3, and T(3) is "X",
      *> so it reads 4: B goes to O(4), to position 3 of O(1) and to
      *> position 2 of O(2). C is invalid on format, so ST, S2 and S3
      *> take M(3), M(4) and M(3). In the first statement A is 2,
      *> which is valid, and T(2) is 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OT.
           05  O  PIC X(3) OCCURS 5.
       01  MT VALUE "abcde".
           05  M  PIC X OCCURS 5.
       01  REC.
           05  A  PIC 9 DEFAULT 3.
           05  T  PIC 9 OCCURS 3 DEFAULT 4.
           05  B  PIC X DESTINATION IS O(T(A)) O(1)(A:1)
                    O(A - 1)(A - 1:1).
           05  C  PIC 9.
       01  RX REDEFINES REC PIC X(6).
       01  SG.
           05  ST PIC X VALIDATE-STATUS IS M(A) WHEN ERROR FOR C.
           05  S2 PIC X VALIDATE-STATUS IS M(A + 1) WHEN ERROR FOR C.
           05  S3 PIC X VALIDATE-STATUS IS M(FUNCTION MAX(A 1))
                  WHEN ERROR FOR C.
       PROCEDURE DIVISION.
       M1.
           MOVE ALL "." TO OT
           MOVE "2151bZ" TO RX
           VALIDATE REC
           DISPLAY "1 [" OT "] " SG
           MOVE ALL "." TO OT
           MOVE "X15XbZ" TO RX
           VALIDATE REC
           DISPLAY "2 [" OT "] " SG
           STOP RUN.
