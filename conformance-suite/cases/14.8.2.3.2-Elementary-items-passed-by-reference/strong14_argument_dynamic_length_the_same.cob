      *>--- conformance-case
      *> id: strong14_argument_dynamic_length_the_same
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of strong14-argument-dynamic-length-differs: the
      *> formal parameter has the DYNAMIC LENGTH clause as the argument
      *> has it, and it has the length of the argument.
       PROGRAM-ID. S14DLAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "QRS" TO A
           CALL "S14DLBC" AS NESTED USING A
           STOP RUN.
       PROGRAM-ID. S14DLBC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "PARAMETER [" L "]"
           GOBACK.
       END PROGRAM S14DLBC.
       END PROGRAM S14DLAC.
