      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-12-ok
      *> rules: [2014-SR-14.9.4.2-12, SR-14.9.4.3-12]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_4_2-12: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12VCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 D PIC X DYNAMIC LENGTH.
       01 H.
          05 E PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           MOVE "abc" TO D
           CALL "S12VCX" USING BY CONTENT H
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12VCX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "CALLED WITH " L
           GOBACK.
       END PROGRAM S12VCX.
       END PROGRAM S12VCM.
