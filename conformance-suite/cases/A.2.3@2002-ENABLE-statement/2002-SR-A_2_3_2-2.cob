      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-2
      *> rules: [2002-SR-A.2.3.2-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.2 SR2 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR2: Cd-name-1 shall reference an input-output CD
      *> when the I-O TERMINAL phrase is specified. Format: ENABLE
      *> {INPUT [TERMINAL]|I-O TERMINAL|OUTPUT} cd-name-1 - no KEY
      *> phrase; what the text leaves to the implementor, which this
      *> test does not show: The ENABLE statement belongs to the
      *> communication facility of Annex A, which the 2002 text makes
      *> optional, so an implementation may omit it. The test also adds
      *> WITH KEY, which the 2002 format lacks, and DISPLAYs numeric
      *> IO-LEN; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBLIO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD IO-CD FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ENABLE I-O TERMINAL IO-CD
               DISPLAY "ENABLED"
           ELSE
               DISPLAY "ENABLE I-O SKIPPED"
           END-IF
           STOP RUN.
