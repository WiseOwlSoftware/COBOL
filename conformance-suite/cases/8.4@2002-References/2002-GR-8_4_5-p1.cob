      *>--- conformance-case
      *> id: 2002-GR-8_4_5-p1
      *> rules: [2002-GR-8.4.5-p1, 2014-GR-8.4.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5 p1 (§2014:8.4.5 p1): "When source elements are
      *> directly or indirectly contained within other source elements,
      *> each source element may use identical user-defined words to
      *> name items independent of the use of these user-defined words
      *> by other source elements."
      *> X is a global name of OUTERP. INNERP, directly contained in
      *> OUTERP, and DEEPP, contained in INNERP, each name an item of
      *> their own X: each displays and changes its own item, and the
      *> others keep their values. Fails if the global name of OUTERP
      *> is taken before the own name of a program one or two levels
      *> down.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           DISPLAY X
           CALL "INNERP"
           DISPLAY X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY X
           MOVE "CHGED" TO X
           DISPLAY X
           CALL "DEEPP"
           DISPLAY X
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "DEEPP".
       PROCEDURE DIVISION.
           DISPLAY X
           MOVE "DEEP2" TO X
           DISPLAY X
           EXIT PROGRAM.
       END PROGRAM DEEPP.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
