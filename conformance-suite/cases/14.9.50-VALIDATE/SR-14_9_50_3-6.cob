      *>--- conformance-case
      *> id: SR-14_9_50_3-6
      *> rules: [SR-14.9.50.3-6]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:14.9.50.3 SR6 (VALIDATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "A VALIDATE statement that specifies more than one identifier
      *> shall not be specified in an exception-checking PERFORM
      *> statement": the second VALIDATE stands in an inline PERFORM with
      *> no WHEN phrase, which is no such statement. Fails if a list is
      *> refused in every inline PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALMULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(3) VALUE 123.
       01 W-B PIC X(3) VALUE "XYZ".
       01  W-A-E PIC ZZ9.
       PROCEDURE DIVISION.
           VALIDATE W-A W-B
           MOVE W-A TO W-A-E
           DISPLAY W-A-E
           DISPLAY W-B
           PERFORM 1 TIMES
               VALIDATE W-A W-B
           END-PERFORM
           DISPLAY "IN PERFORM"
           STOP RUN.
