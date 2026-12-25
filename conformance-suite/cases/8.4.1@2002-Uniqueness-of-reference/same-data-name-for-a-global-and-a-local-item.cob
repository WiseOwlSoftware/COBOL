      *>--- conformance-case
      *> id: same-data-name-for-a-global-and-a-local-item
      *> rules: [2002-SR-8.4.1.1-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: same-data-name-for-a-global-and-a-local-item-control
      *>---
      *> §2002:8.4.1.1 p3: "The same data-name shall not be used as the
      *> name of an item possessing the global attribute and as the name
      *> of any other data item described in the source element that
      *> describes that global data item." No statement refers to the
      *> name, so no rule of qualification is involved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLBDUP02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DUP-NAME PIC X VALUE "A" GLOBAL.
       01 GRP.
<<        02 DUP-NAME PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
