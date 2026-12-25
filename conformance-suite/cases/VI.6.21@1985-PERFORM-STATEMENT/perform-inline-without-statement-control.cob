      *>--- conformance-case
      *> id: perform-inline-without-statement-control
      *> rules: [1985-SR-VI.6.21.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-inline-without-statement:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFNOI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 2 TIMES CONTINUE END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
