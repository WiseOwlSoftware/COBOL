      *>--- conformance-case
      *> id: SR-14_9_29_3-4
      *> rules: [SR-14.9.29.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.29.3 SR4 (RAISE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: in Format 3 of PERFORM an exception-name
      *> follows WHEN directly (§2023:14.9.28.2 Format 3; WHEN EXCEPTION
      *> is followed by file-names). EC-SIZE-OVERFLOW is fatal, and
      *> after the WHEN phrase a fatal condition terminates the run unit
      *> (§2023:14.9.28.4 GR20, §2023:14.6.13.1.3): the test raises the
      *> nonfatal EC-OVERFLOW-STRING, after whose WHEN phrase execution
      *> continues after the RAISE statement.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISEPF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "BEFORE"
               RAISE EXCEPTION EC-OVERFLOW-STRING
               DISPLAY "AFTER"
           WHEN EC-OVERFLOW-STRING
               DISPLAY "CAUGHT"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
