      *>--- conformance-case
      *> id: l1-bool-condition-length-8
      *> rules: [2002-SR-8.8.4.1.2.2-1, 2014-SR-8.8.4.1.2.2-1,
      *>    SR-8.8.4.3.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1-bool-condition-length-8-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.3.3 SR1 (§2002:8.8.4.1.2.2 SR1, §2014:8.8.4.1.2.2
      *> SR1): "Boolean-expression-1 shall reference only boolean
      *> items of length 1." The marked condition is one boolean item
      *> of length 8. Fails if only the operands of a boolean operator
      *> are held to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEN8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B8 PIC 1(8) VALUE B"00000001".
       01  B1 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF B8
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
