      *>--- conformance-case
      *> id: function-as-a-receiving-operand-control
      *> rules: [1985-SR-IV.4.3.8.3.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> function-as-a-receiving-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRECV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "xyz" TO A
           DISPLAY "OK".
           STOP RUN.
