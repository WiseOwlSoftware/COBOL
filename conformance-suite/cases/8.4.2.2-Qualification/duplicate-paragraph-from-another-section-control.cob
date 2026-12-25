      *>--- conformance-case
      *> id: duplicate-paragraph-from-another-section-control
      *> rules: [SR-8.4.2.2.3-7, 2014-SR-8.4.1.1.2-7,
      *>    2002-SR-8.4.1.1.2-5, 1985-SR-IV.4.3.8.1-L2.6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of duplicate-paragraph-from-another-section: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPPARAC.
       PROCEDURE DIVISION.
       S-MAIN SECTION.
       P-REF.
           PERFORM DUP-P OF S-ONE.
           STOP RUN.
       S-ONE SECTION.
       DUP-P.
           DISPLAY "FIRST".
       DUP-Q.
           DISPLAY "SECOND".
