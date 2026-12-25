      *>--- conformance-case
      *> id: same-data-name-for-a-global-and-a-local-item-control
      *> rules: [2002-SR-8.4.1.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of same-data-name-for-a-global-and-a-local-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLBDUP02-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DUP-NAME PIC X VALUE "A" GLOBAL.
       01 GRP.
          02 DUP-2 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
