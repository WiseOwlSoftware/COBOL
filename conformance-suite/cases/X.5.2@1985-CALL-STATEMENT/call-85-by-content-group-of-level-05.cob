      *>--- conformance-case
      *> id: call-85-by-content-group-of-level-05
      *> rules: [1985-SR-X.5.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: call-85-by-content-group-of-level-05-control
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR3: each of the operands in the USING phrase
      *> "must be a level 01 data item, a level 77 data item, or an
      *> elementary data item." Both operands are passed BY CONTENT:
      *> FIRST-OP is of level 77, GRP a group of level 05.
      *> Fails if only an operand passed BY REFERENCE is held to the
      *> rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  FIRST-OP PIC X VALUE "F".
       01  REC.
           05  GRP.
               10  FLD-A PIC X VALUE "A".
               10  FLD-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "CALCONS" USING BY CONTENT FIRST-OP GRP.
           STOP RUN.
       END PROGRAM CALCON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCONS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  K PIC X.
       01  L PIC X(2).
       PROCEDURE DIVISION USING K L.
       S-P.
           DISPLAY "IN " K L.
           EXIT PROGRAM.
       END PROGRAM CALCONS.
