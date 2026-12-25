      *>--- conformance-case
      *> id: blank-when-zero-item-as-an-addend-85
      *> rules: [1985-GR-VI.5.4.4-2, 1985-SR-VI.6.6.3-1]
      *> flag: {kind: syntax, at: [85], why: "The syntax rule of ADD
      *>    asks for a numeric item, and the clauses of the entry give
      *>    the category"}
      *> control: blank-when-zero-item-as-an-addend-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.4.4 GR2: "When the BLANK WHEN ZERO clause is used for
      *> an item whose PICTURE is numeric, the category of the item is
      *> considered to be numeric edited." So WP is no numeric item, and
      *> §1985:VI.6.6.3 SR1 allows it as no addend. A compiler that
      *> reads the PICTURE alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WP PIC 9(3) BLANK WHEN ZERO VALUE "005".
       01  N PIC 9(3) VALUE 1.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
<<         ADD WP TO N.
           MOVE N TO N-E.
           DISPLAY "N=" N-E.
           STOP RUN.
