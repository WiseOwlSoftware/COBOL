      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_7_4-2
      *> rules: [1985-GR-VI.6.7.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.7.4 GR2 (THE ALTER STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 50.
       P1.
           ALTER P2 TO PROCEED TO P4.
       P2.
           GO TO P3.
       P3.
           DISPLAY "NOT ALTERED".
           EXIT PROGRAM.
       P4.
           DISPLAY "ALTERED".
           EXIT PROGRAM.
       END PROGRAM ALTTST.
      *>--- test
      *> id: 1985-SR-VI_6_7_3-1
      *> rules: [1985-SR-VI.6.7.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.7.3 SR1 (THE ALTER STATEMENT). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTR85.
       PROCEDURE DIVISION.
       P0.
           ALTER P1 TO PROCEED TO P3.
       P1.
           DISPLAY "IN P1" GO TO P2.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
      *>--- test
      *> id: pb5195-alter-one-paragraph-section-85
      *> rules: [1985-SR-VI.6.7.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5195 - §1985:VI.6.7.3 SR1: "Procedure-name-1 is the
      *> name of a paragraph that contains a single sentence consisting
      *> of a GO TO statement without the DEPENDING phrase." (cite.py:
      *> OK). S7 is a SECTION whose one paragraph P7 is such a sentence;
      *> S7 is still the name of a section, not of a paragraph, so the
      *> ALTER is refused (COBOL1757). It used to compile and alter P7's
      *> GO TO through the section-name ("P3 ALTERED").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5195AS.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           ALTER S7 TO PROCEED TO P3.
           GO TO S7.
       S7 SECTION.
       P7.
           GO TO P2.
       S8 SECTION.
       P2.
           DISPLAY "P2 NOT ALTERED".
           STOP RUN.
       P3.
           DISPLAY "P3 ALTERED".
           STOP RUN.
