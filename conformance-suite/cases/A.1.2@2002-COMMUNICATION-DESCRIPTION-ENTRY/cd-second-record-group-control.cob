      *>--- conformance-case
      *> id: cd-second-record-group-control
      *> rules: [2002-SR-A.1.2.2-5, 1985-SR-XIV.2.2.3-5,
      *>     2002-SR-A.1.2.2-14, 1985-SR-XIV.2.2.3-14]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of cd-input-second-record-subordinate-value and
      *> cd-io-second-record-subordinate-value: the second record of
      *> the input CD (87 positions) and of the input-output CD (33) is
      *> a group, and only the first record has a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSRGC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           TEXT LENGTH IS IN-LEN.
       01 IN-1 PIC X(87) VALUE SPACE.
       01 IN-2.
          02 IN-2A PIC X(80).
          02 IN-2B PIC X(7).
       CD COUT FOR OUTPUT
           DESTINATION COUNT IS D-CNT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1
           TEXT LENGTH IS O-LEN.
       01 OUT-1 PIC X(40) VALUE SPACE.
       01 OUT-2 PIC X(40).
       CD CIO FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN.
       01 IO-1 PIC X(33) VALUE SPACE.
       01 IO-2.
          02 IO-2A PIC X(30).
          02 IO-2B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0" TO
               EK (1).
           MOVE "T1" TO
               SD1 (1).
           DISPLAY "OK".
           STOP RUN.
