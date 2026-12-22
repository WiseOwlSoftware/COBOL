      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_2-p1-2
      *> rules: [2002-GR-8.3.1.1.1.2-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDNAMEW.
      *> §2002:8.3.1.1.1.2 p1 - a cd-name identifies an MCS interface
      *> area described in a CD entry. Two CDs, two areas: a statement
      *> naming CD-A takes its queue name from, and reports into, the
      *> area of CD-A only. No queue named is known to the MCS, so the
      *> status key of the area acted on becomes 20; the other keeps ZZ.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-A FOR INPUT
           SYMBOLIC QUEUE IS Q-A
           STATUS KEY IS ST-A
           MESSAGE COUNT IS CNT-A.
       01 REC-A PIC X(87).
       CD CD-B FOR INPUT
           SYMBOLIC QUEUE IS Q-B
           STATUS KEY IS ST-B
           MESSAGE COUNT IS CNT-B.
       01 REC-B PIC X(87).
       PROCEDURE DIVISION.
           MOVE "NOQUEUEA" TO Q-A
           MOVE "NOQUEUEB" TO Q-B
           MOVE "ZZ" TO ST-A ST-B
           ACCEPT CD-A MESSAGE COUNT
           DISPLAY "A=" ST-A " B=" ST-B
           MOVE "ZZ" TO ST-A
           ACCEPT CD-B MESSAGE COUNT
           DISPLAY "A=" ST-A " B=" ST-B
           STOP RUN.
