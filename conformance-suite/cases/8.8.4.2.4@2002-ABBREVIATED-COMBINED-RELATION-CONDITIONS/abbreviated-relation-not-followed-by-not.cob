      *>--- conformance-case
      *> id: abbreviated-relation-not-followed-by-not
      *> rules: [2002-SR-8.8.4.2.4.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: abbreviated-relation-not-followed-by-not-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTNOTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF A = 1 AND NOT NOT A = 2
               DISPLAY "Y"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
