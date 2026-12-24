      *>--- conformance-case
      *> id: SR-7_2_4_3-7
      *> rules: [SR-7.2.4.3-7, 2014-SR-7.2.3.2-7, 2002-SR-7.1.3.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR7 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if a partial word that is no literal is refused, or is
      *> not replaced: PFXA and CNTOLD are not defined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLPW.
       REPLACE LEADING ==PFX== BY ==WS==
               TRAILING ==OLD== BY ==NEW==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WSA      PIC X(4) VALUE "GOOD".
       01 CNTNEW   PIC X(7) VALUE "NEW-ONE".
       PROCEDURE DIVISION.
           DISPLAY PFXA
           DISPLAY CNTOLD
           STOP RUN.
