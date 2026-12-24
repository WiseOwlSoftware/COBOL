      *>--- conformance-case
      *> id: suite14-formal-item-subordinate
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2002-SR-14.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_formal_parameter_redefined_later
      *> source-format: fixed
      *>---
      *> §2014:14.2.2 SR1: "Data-name-1 shall be defined as a level 01
      *> entry or a level 77 entry in the linkage section."
      *> §2014:14.2.2 SR1: "The data description entry for data-name-1
      *> shall not contain a BASED clause or a REDEFINES clause."
      *> The formal parameter is in the linkage section but subordinate
      *> to a level 01 entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W15TVIJI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W15TVIJIN" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W15TVIJIN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 L PIC X(4).
<<     PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L
           CONTINUE
           GOBACK.
       END PROGRAM W15TVIJIN.
       END PROGRAM W15TVIJI.
