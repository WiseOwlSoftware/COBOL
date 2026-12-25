      *>--- conformance-case
      *> id: picture-string-without-a-separator-after-it-85-control
      *> rules: [1985-SR-IV.4.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> picture-string-without-a-separator-after-it-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICGLUEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A.
           STOP RUN.
