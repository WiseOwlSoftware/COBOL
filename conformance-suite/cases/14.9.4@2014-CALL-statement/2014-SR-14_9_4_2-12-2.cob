      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-12-2
      *> rules: [2014-SR-14.9.4.2-12, SR-14.9.4.3-12]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-14_9_4_2-12-2-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR12 (§2023:14.9.4.3 SR12): "Identifier-2 shall
      *> not reference a variable-length group." G on the marked line
      *> is one because of its dynamic-capacity table, and holds no
      *> item with the DYNAMIC LENGTH clause. The control has a table
      *> of three occurrences. Fails if a compiler looks only for a
      *> DYNAMIC LENGTH item in the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 D PIC X OCCURS DYNAMIC CAPACITY IN K.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO D (1)
           MOVE "B" TO D (2)
           MOVE "C" TO D (3)
<<         CALL "S12X" USING G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED WITH " L
           GOBACK.
       END PROGRAM S12X.
       END PROGRAM S12M.
