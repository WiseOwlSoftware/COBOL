      *>--- conformance-case
      *> id: SR-8_4_2_2_1-6
      *> rules: [SR-8.4.2.2.1-6, GR-8.3.2.2.28-p1, 2014-SR-8.4.1.1-6,
      *>    2014-GR-8.3.1.1.1.27-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR6 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALPARA.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM SEC-A
           PERFORM SEC-B
           STOP RUN.
       SEC-A SECTION.
       A-START.
           PERFORM P1
           GO TO A-EXIT.
       P1.
           DISPLAY "P1 IN SEC-A".
       A-EXIT.
           EXIT.
       SEC-B SECTION.
       B-START.
           PERFORM P1
           GO TO B-EXIT.
       P1.
           DISPLAY "P1 IN SEC-B".
       B-EXIT.
           EXIT.
