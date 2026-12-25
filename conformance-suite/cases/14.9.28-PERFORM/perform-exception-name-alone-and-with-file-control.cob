      *>--- conformance-case
      *> id: perform-exception-name-alone-and-with-file-control
      *> rules: [SR-14.9.28.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of perform-exception-name-alone-and-with-file: the
      *> same program with another exception-name in the first WHEN
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXAF-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pfxaff.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "BODY"
           WHEN EC-SIZE
               DISPLAY "A"
           WHEN EC-I-O-AT-END FILE F
               DISPLAY "B"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
