      *>--- conformance-case
      *> id: pb8127_default_established_in_order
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
      *> item". The default of A depends on the occurrence, DX(1),
      *> DX(2) and DX(3), so format validation establishes it at each
      *> occurrence, and the defaults of B, C, D and E, which follow
      *> it (14.9.50.4 GR10; 2002 14.8.46.3 GR10, 2014 14.9.46.3
      *> GR10), read it. First A(1) is 3, valid, and A(2) reads
      *> DX(2), 3: B is 3, C is DX(3), 1, D is 3 and E is DX(4), 4.
      *> Then A(1) reads DX(1), 2, and A(2) is 1, valid: B is 1, C is
      *> DX(2), 3, D is 1 and E is DX(2), 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DV VALUE "2314".
           05  DX PIC 9 OCCURS 4.
       01  Q.
           05  Q1 PIC 9.
           05  Q2 PIC 9.
           05  Q3 PIC 9.
           05  Q4 PIC 9.
       01  REC.
           05  T  OCCURS 3 VARYING K.
               10  A PIC 9 DEFAULT DX(K).
           05  B  PIC 9 DEFAULT A(2) DESTINATION IS Q1.
           05  C  PIC 9 DEFAULT DX(A(1)) DESTINATION IS Q2.
           05  D  PIC 9 DEFAULT B DESTINATION IS Q3.
           05  E  PIC 9 DEFAULT DX(D + 1) DESTINATION IS Q4.
       01  RX REDEFINES REC PIC X(7).
       PROCEDURE DIVISION.
       M1.
           MOVE "3X9XXXX" TO RX
           VALIDATE REC
           DISPLAY "1 [" Q "]"
           MOVE "X1XXXXX" TO RX
           VALIDATE REC
           DISPLAY "2 [" Q "]"
           STOP RUN.
