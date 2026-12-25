      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-12
      *> rules: [2014-SR-14.9.4.2-12, SR-14.9.4.3-12]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-14_9_4_2-12-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR12, §2023:14.9.4.3 SR12: "Identifier-2 shall
      *> not reference a variable-length group." G on the marked line
      *> is one, and is passed by content. Fails if only an argument
      *> passed by reference is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12VM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 D PIC X DYNAMIC LENGTH.
       01 H.
          05 E PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           MOVE "abc" TO D
<<         CALL "S12VX" USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12VX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "CALLED WITH " L
           GOBACK.
       END PROGRAM S12VX.
       END PROGRAM S12VM.
