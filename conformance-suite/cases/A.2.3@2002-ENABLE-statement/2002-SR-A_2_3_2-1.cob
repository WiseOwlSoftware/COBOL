      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-1
      *> rules: [2002-SR-A.2.3.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.2 SR1 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: A.2.3.1 format is ENABLE {INPUT [TERMINAL] | I-O
      *> TERMINAL | OUTPUT} cd-name-1, with no WITH KEY phrase; SR1:
      *> cd-name-1 shall reference an input CD when INPUT is specified;
      *> what the text leaves to the implementor, which this test does
      *> not show: The communication facility (COMMUNICATION SECTION,
      *> CD, ENABLE) is in Annex A, an optional element an
      *> implementation may omit. Only acceptance of ENABLE INPUT naming
      *> an input CD can be shown; whether it is supported at all is
      *> open; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENABIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG                  PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-REC                PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ENABLE INPUT CD-IN
           END-IF
           DISPLAY "ENABLE INPUT WITH INPUT CD ACCEPTED"
           STOP RUN.
