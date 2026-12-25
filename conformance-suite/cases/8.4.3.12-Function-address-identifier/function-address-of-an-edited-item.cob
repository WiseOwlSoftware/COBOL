      *>--- conformance-case
      *> id: function-address-of-an-edited-item
      *> rules: [SR-8.4.3.12.3-1, 2014-SR-8.4.2.12.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb452-function-address-operand-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.3 SR1 (§2014:8.4.2.12.2 SR1): "Identifier-1
      *> shall be of category alphanumeric or national." WS-N is of the
      *> category alphanumeric-edited, which belongs to the class
      *> alphanumeric.
      *> A compiler that asks for the class and not the category fails.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FAEDBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 2
           GOBACK.
       END FUNCTION FAEDBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FAEDIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FAEDBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FPD USAGE FUNCTION-POINTER TO FAEDBL.
       01 WS-N PIC X(3)/X(3) VALUE "NOS/UCH".
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET FPD TO ADDRESS OF FUNCTION WS-N
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FAEDIT.
