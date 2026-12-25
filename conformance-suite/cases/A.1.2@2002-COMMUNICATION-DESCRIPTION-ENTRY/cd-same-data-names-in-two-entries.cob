      *>--- conformance-case
      *> id: cd-same-data-names-in-two-entries
      *> rules: [2002-SR-A.1.2.2-6, 2002-SR-A.1.2.2-10,
      *>    2002-SR-A.1.2.2-15, 1985-SR-XIV.2.2.3-6,
      *>    1985-SR-XIV.2.2.3-10, 1985-SR-XIV.2.2.3-15]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR6, SR10 and SR15 (§1985:XIV.2.2.3 SR6, SR10 and
      *> SR15) ask for data-names that are "unique within a CD entry",
      *> no more. So the data-names NA and SA stand in two input
      *> entries, NB and SB in two output entries, NC and SC in two
      *> input-output entries. The cd-name qualifies each, and each of
      *> the twelve items keeps the value moved to it. A compiler with
      *> one set of names for the communication section refuses the
      *> second entry; one with one area for both shows the second
      *> value twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSAMEN.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  I1 FOR INPUT SYMBOLIC QUEUE IS NA STATUS KEY IS SA.
       CD  I2 FOR INPUT SYMBOLIC QUEUE IS NA STATUS KEY IS SA.
       CD  O1 FOR OUTPUT STATUS KEY IS SB SYMBOLIC DESTINATION IS NB.
       CD  O2 FOR OUTPUT STATUS KEY IS SB SYMBOLIC DESTINATION IS NB.
       CD  X1 FOR I-O SYMBOLIC TERMINAL IS NC STATUS KEY IS SC.
       CD  X2 FOR I-O SYMBOLIC TERMINAL IS NC STATUS KEY IS SC.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "I-ONE" TO NA OF I1.
           MOVE "I-TWO" TO NA OF I2.
           MOVE "AA" TO SA OF I1.
           MOVE "BB" TO SA OF I2.
           MOVE "O-ONE" TO NB OF O1.
           MOVE "O-TWO" TO NB OF O2.
           MOVE "CC" TO SB OF O1.
           MOVE "DD" TO SB OF O2.
           MOVE "X-ONE" TO NC OF X1.
           MOVE "X-TWO" TO NC OF X2.
           MOVE "EE" TO SC OF X1.
           MOVE "FF" TO SC OF X2.
           DISPLAY SA OF I1 " " NA OF I1 " " SA OF I2 " " NA OF I2.
           DISPLAY SB OF O1 " " NB OF O1 " " SB OF O2 " " NB OF O2.
           DISPLAY SC OF X1 " " NC OF X1 " " SC OF X2 " " NC OF X2.
           STOP RUN.
