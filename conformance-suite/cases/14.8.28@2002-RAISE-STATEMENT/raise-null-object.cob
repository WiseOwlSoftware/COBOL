      *>--- conformance-case
      *> id: raise-null-object
      *> rules: [2002-SR-14.8.28.2-2, 2014-SR-14.9.28.2-2,
      *>    SR-14.9.29.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: raise-null-object-control
      *>---
      *> The leg of §2002:14.8.28.2 SR2, §2014:14.9.28.2 SR2,
      *> §2023:14.9.29.3 SR2: the predefined object reference NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSNUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF O NOT = NULL
<<             RAISE NULL
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
