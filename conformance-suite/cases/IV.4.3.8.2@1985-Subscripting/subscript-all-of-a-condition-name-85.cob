      *>--- conformance-case
      *> id: subscript-all-of-a-condition-name-85
      *> rules: [1985-SR-IV.4.3.8.2.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: subscript-all-of-a-condition-name-85-control
      *>---
      *> §1985:IV.4.3.8.2.3 SR7: the subscript ALL "may not be used when
      *> condition-name-1 is specified". E-ON is the condition-name of a
      *> table element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLCND85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 E PIC X OCCURS 3.
             88 E-ON VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "A" TO G.
<<         IF E-ON (ALL) DISPLAY "ON".
           DISPLAY "OK".
           STOP RUN.
