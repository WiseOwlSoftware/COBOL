      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1_2-5
      *> rules: [2002-SR-8.4.1.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1.2 SR5 (Qualification). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALPARA.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM A-GO
           PERFORM B-GO
           PERFORM P1 OF SEC-B
           STOP RUN.
       SEC-A SECTION.
       A-GO.
           PERFORM P1.
       P1.
           DISPLAY "IN A".
       SEC-B SECTION.
       B-GO.
           PERFORM P1.
       P1.
           DISPLAY "IN B".
