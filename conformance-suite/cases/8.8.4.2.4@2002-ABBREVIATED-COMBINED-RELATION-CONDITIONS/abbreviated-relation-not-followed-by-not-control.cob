      *>--- conformance-case
      *> id: abbreviated-relation-not-followed-by-not-control
      *> rules: [2002-SR-8.8.4.2.4.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> abbreviated-relation-not-followed-by-not:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTNOTAB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 1 AND NOT A = 2
               DISPLAY "Y"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
