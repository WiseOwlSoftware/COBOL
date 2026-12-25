      *>--- conformance-case
      *> id: abbreviated-relation-not-followed-by-is-not
      *> rules: [2002-SR-8.8.4.2.4.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: abbreviated-relation-not-followed-by-is-not-control
      *>---
      *> §2002:8.8.4.2.4.2 SR3: "The word NOT shall not be followed
      *> immediately by the word NOT or the words IS NOT." The marked
      *> line writes NOT IS NOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTISNAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF A = 1 AND NOT IS NOT = 2
               DISPLAY "Y"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
