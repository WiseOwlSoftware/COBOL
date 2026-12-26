      *>--- conformance-case
      *> id: pb5606-same-as-communication-item-control
      *> rules: [2002-SR-13.16.47.2-7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of pb5606-same-as-communication-item: data-name-1
      *> is W1B, described in the working-storage section, which
      *> §2002:13.16.47.2 SR7 names. C1 has four characters, as W1B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5606DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1B PIC X(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 SAME AS W1B.
           05 C2 PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCD" TO C1
           DISPLAY C1
           STOP RUN.
