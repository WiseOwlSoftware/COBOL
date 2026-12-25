      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-3
      *> rules: [1985-SR-X.5.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_5_2_3-3-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR3: each USING operand shall be a data item of
      *> the file, working-storage, communication or linkage section, of
      *> level 01 or 77 or elementary. GRP is a group of level 05. The
      *> control passes REC, a group of level 01. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  GRP.
               10  FLD-A PIC X VALUE "A".
               10  FLD-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "CALGRPS" USING GRP.
           STOP RUN.
       END PROGRAM CALGRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALGRPS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(2).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALGRPS.
