      *>--- conformance-case
      *> id: SR-8_4_2_2_3-7
      *> rules: [SR-8.4.2.2.3-7, GR-8.3.2.2.28-p1, SR-14.4.1-p1,
      *>    2014-SR-8.4.1.1.2-3, SR-8.4.2.2.3-3, 2014-SR-8.4.1.1.2-7,
      *>    2014-GR-8.3.1.1.1.27-p1, 2014-SR-14.4-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.3 SR7 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALPARA.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-START.
           PERFORM S1
           PERFORM PARA OF S2
           STOP RUN.
       S1 SECTION.
       S1-START.
           PERFORM PARA
           GO TO S1-EXIT.
       PARA.
           DISPLAY "S1-PARA".
       S1-EXIT.
           EXIT.
       S2 SECTION.
       PARA.
           DISPLAY "S2-PARA".
