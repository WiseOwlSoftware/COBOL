      *>--- conformance-case
      *> id: SR-14_9_17_3-3
      *> rules: [SR-14.9.17.3-3, GR-14.6.13.1.6-T13.141]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.3 SR3 (GO TO statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.17.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPERF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "START"
               DIVIDE A BY B GIVING C
               DISPLAY "NOT REACHED"
           WHEN EC-SIZE
               DISPLAY "CAUGHT"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
