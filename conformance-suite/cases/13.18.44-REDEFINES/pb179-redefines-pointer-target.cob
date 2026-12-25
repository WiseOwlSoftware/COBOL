      *>--- conformance-case
      *> id: pb179-redefines-pointer-target
      *> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
      *>    2002-SR-13.16.42.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_target_of_class_alphanumeric
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB179B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
<<     01 WS-A REDEFINES WS-P PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
