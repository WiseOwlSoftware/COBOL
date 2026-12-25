      *>--- conformance-case
      *> id: r85-initialize-by-an-index-data-item
      *> rules: [1985-SR-VI.6.17.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-initialize-by-an-index-data-item-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR5: "An index data item may not appear as an
      *> operand of an INITIALIZE statement."
      *> IX, an index data item, is identifier-2, the operand after
      *> BY. Fails if the marked line is accepted in silence, as by a
      *> compiler that checks the receiving operand only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIBYIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX USAGE INDEX.
       01  NN PIC 9(4) VALUE 12.
       01  G.
           05  N PIC 9(4).
       01  NE PIC Z(3)9.
       PROCEDURE DIVISION.
       M.
<<         INITIALIZE G REPLACING NUMERIC DATA BY IX.
           MOVE N TO NE.
           DISPLAY NE.
           STOP RUN.
