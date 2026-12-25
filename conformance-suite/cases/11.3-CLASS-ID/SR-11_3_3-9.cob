      *>--- conformance-case
      *> id: SR-11_3_3-9
      *> rules: [SR-11.3.3-9, 2014-GR-12.3.7.3-8, 2014-GR-9.3.12-p1,
      *>    2014-FMT-12.3.7.1, 2014-SR-11.3.2-9, 2014-FMT-10.6.1]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.3.3 SR9 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.3.3 SR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Alpha.
       END CLASS Alpha.
       IDENTIFICATION DIVISION.
       CLASS-ID. Beta.
       END CLASS Beta.
       IDENTIFICATION DIVISION.
       CLASS-ID. Pair USING P1 P2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1
           CLASS P2.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       PROCEDURE DIVISION.
           DISPLAY "GREET"
           GOBACK.
       END METHOD Greet.
       END FACTORY.
       END CLASS Pair.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Alpha
           CLASS Beta
           CLASS Pair
           CLASS AB EXPANDS Pair USING Alpha Beta.
       PROCEDURE DIVISION.
           INVOKE AB "Greet"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
