      *>--- conformance-case
      *> id: cd-entry-refusal-control
      *> rules: [2002-SR-A.1.2.2-5, 2002-SR-A.1.2.2-6,
      *>     2002-SR-A.1.2.2-9, 2002-SR-A.1.2.2-10, 2002-SR-A.1.2.2-12,
      *>     2002-SR-A.1.2.2-14, 2002-SR-A.1.2.2-15, 2002-SR-A.1.2.2-4,
      *>     1985-SR-XIV.2.2.3-12, 1985-SR-XIV.2.2.3-14,
      *>     1985-SR-XIV.2.2.3-5, 1985-SR-XIV.2.2.3-9,
      *>     1985-SR-XIV.2.2.3-4]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused CD entries of §2002:A.1.2.2:
      *> records of exactly 87 and 33 positions, a VALUE clause in the
      *> first redefinition alone, data-names unique in each entry, and
      *> subscripted references to the table items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDOK.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           TEXT LENGTH IS IN-LEN.
       01 IN-1 PIC X(87) VALUE SPACE.
       01 IN-2 PIC X(87).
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
       01 IO-2 PIC X(33).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0" TO
               EK (1).
           MOVE "T1" TO
               SD1 (1).
           DISPLAY "OK".
           STOP RUN.
