      *>--- conformance-case
      *> id: inspect_subscript_in_the_item
      *> rules: [1985-GR-VI.6.18.4-5, 2002-GR-14.8.21.3-5,
      *>    2014-GR-14.9.21.3-6, GR-14.9.22.4-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.4 GR5, under ALL FORMATS: a subscript "is
      *> evaluated only once as the first operation in the execution of
      *> the INSPECT statement"; §2002:14.8.21.3 GR5, §2014:14.9.21.3
      *> GR6 and §2023:14.9.22.4 GR6: "Item identification for any
      *> identifier is done only once as the first operation in the
      *> execution of the INSPECT statement".
      *> N, the first character of W, is the subscript, and the
      *> statement itself changes it from 1 to 2. T is P, Q, R and V is
      *> 2P, 9Q.
      *> Format 2 with identifier-5, format 3 with identifier-5 and
      *> format 4 with identifier-7: the subscript is 1, and W becomes
      *> 2PB. An evaluation when the A is reached takes occurrence 2
      *> and gives 2QB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W.
           05  N PIC 9.
           05  R PIC X(2).
       01  TT VALUE "PQR".
           05  T PIC X OCCURS 3 TIMES.
       01  VT VALUE "2P9Q".
           05  V PIC X(2) OCCURS 2 TIMES.
       01  K PIC 9 VALUE 0.
       01  KE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1AB" TO W.
           INSPECT W REPLACING ALL "1" BY "2" ALL "A" BY T (N).
           DISPLAY "2 " W.
           MOVE "1AB" TO W.
           INSPECT W TALLYING K FOR ALL "1"
               REPLACING ALL "1" BY "2" ALL "A" BY T (N).
           MOVE K TO KE.
           DISPLAY "3 " W " " KE.
           MOVE "1AB" TO W.
           INSPECT W CONVERTING "1A" TO V (N).
           DISPLAY "4 " W.
           STOP RUN.
