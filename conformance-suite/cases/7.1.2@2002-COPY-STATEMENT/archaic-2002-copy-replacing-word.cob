      *>--- conformance-case
      *> id: archaic-2002-copy-replacing-word
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> flag: {kind: archaic, at: [2002, 2014]}
      *> control: archaic-2002-copy-replacing-word-control
      *> files: [OBSLIB.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9 is the same rule):
      *> "Text-1 and text-2 are archaic features and their use should
      *> be avoided."
      *> §2002:4.2.11: a warning mechanism is "to indicate use of an
      *> archaic language element". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<         COPY OBSLIB REPLACING W-A (1) BY W-C (1).
       01  W-D PIC X VALUE "6".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-B W-D.
           STOP RUN.
