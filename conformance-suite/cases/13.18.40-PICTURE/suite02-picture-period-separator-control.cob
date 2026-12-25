      *>--- conformance-case
      *> id: suite02-picture-period-separator-control
      *> rules: [SR-13.18.40.3-7, 2014-SR-8.3.2-8, 2014-SR-13.18.40.2-7,
      *>    SR-8.3.5-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of suite02-picture-period-space-separator-refused:
      *> the separator period follows the character-string ZZ9. at once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02PSPRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 EDITED PIC ZZ9..
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO EDITED
           DISPLAY "[" EDITED "]"
           STOP RUN.
