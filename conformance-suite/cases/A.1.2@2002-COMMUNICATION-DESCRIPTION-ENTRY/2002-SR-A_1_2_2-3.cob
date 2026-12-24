      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-3
      *> rules: [2002-SR-A.1.2.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR3: "Except for the INITIAL clause, the
      *> optional clauses may be written in any order." The clauses of
      *> an input CD are written in another order than the general
      *> format has: MESSAGE COUNT, STATUS KEY, SYMBOLIC QUEUE. The
      *> program is accepted, and the record described after the entry
      *> shows that the queue and the status still stand at their own
      *> positions of the area. A compiler that needs the order of the
      *> format, or that places the items in the order written, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MC-ED PIC Z(5)9.
       COMMUNICATION SECTION.
       CD  CM-IN FOR INPUT
           MESSAGE COUNT IS MC
           STATUS KEY IS SK
           SYMBOLIC QUEUE IS SQ.
       01  CM-REC.
           02  R-Q   PIC X(12).
           02  FILLER PIC X(67).
           02  R-SK  PIC XX.
           02  FILLER PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEA" TO SQ
           MOVE 7 TO MC
           MOVE "00" TO SK
           DISPLAY R-Q(1:6)
           DISPLAY R-SK
           MOVE MC TO MC-ED
           DISPLAY MC-ED
           STOP RUN.
