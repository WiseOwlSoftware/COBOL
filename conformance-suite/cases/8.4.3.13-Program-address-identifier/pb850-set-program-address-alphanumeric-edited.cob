      *>--- conformance-case
      *> id: pb850-set-program-address-alphanumeric-edited
      *> rules: [2002-SR-8.4.2.12.2-1, 2014-SR-8.4.2.13.2-1,
      *>    SR-8.4.3.13.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    program-address-identifier-numeric-operand-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.3 SR1 (§2014:8.4.2.13.2 SR1, §2002:8.4.2.12.2
      *> SR1): "Identifier-1 shall be of category alphanumeric or
      *> national." N is of the category alphanumeric-edited, which
      *> belongs to the class alphanumeric.
      *> A compiler that asks for the class and not the category fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAIDEDI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 N PIC X(3)/X(3) VALUE "NOS/UCH".
       PROCEDURE DIVISION.
<<         SET PP TO ADDRESS OF PROGRAM N
           DISPLAY "OK"
           STOP RUN.
