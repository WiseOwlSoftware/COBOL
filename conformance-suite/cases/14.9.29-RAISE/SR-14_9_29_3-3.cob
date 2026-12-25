      *>--- conformance-case
      *> id: SR-14_9_29_3-3
      *> rules: [SR-14.9.29.3-3, 2014-GR-14.9.28.3-2, GR-14.9.29.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.29.3 SR3 (RAISE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.29.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MyExc INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS MyExc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MyExc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EXC USAGE OBJECT REFERENCE MyExc.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SEC SECTION.
           USE AFTER EXCEPTION OBJECT MyExc.
       EXC-PARA.
           DISPLAY "CAUGHT"
           IF EXCEPTION-OBJECT = WS-EXC
               DISPLAY "SAME OBJECT"
           ELSE
               DISPLAY "OTHER OBJECT"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           INVOKE MyExc "New" RETURNING WS-EXC
           RAISE WS-EXC
           DISPLAY "NOT CAUGHT"
           STOP RUN.
       END PROGRAM RAISETST.
