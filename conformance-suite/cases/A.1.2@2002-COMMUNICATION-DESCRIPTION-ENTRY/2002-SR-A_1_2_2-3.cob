      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-3
      *> rules: [2002-SR-A.1.2.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR3 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR3: Except for the INITIAL clause, the
      *> optional clauses may be written in any order. GR2 fixes queue
      *> at positions 1-12, status key at 80-81, whatever order the
      *> clauses take; what the text leaves to the implementor, which
      *> this test does not show: The CD entry belongs to the
      *> communication facility of Annex A, an optional element an
      *> implementation may omit. Whether any CD entry is accepted at
      *> all is the implementor's choice. Separately, DISPLAY MC shows
      *> an unedited numeric item, whose display form is the
      *> implementor's; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
