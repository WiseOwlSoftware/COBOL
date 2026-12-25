      *>--- conformance-case
      *> id: s14-call-variable-length-group
      *> rules: [2014-SR-14.9.4.2-12, SR-14.9.4.3-12]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: s14-call-variable-length-group-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR12: identifier-2 does not reference a
      *> variable-length group. G on the marked line is one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 D PIC X DYNAMIC LENGTH.
       01 H.
          02 E PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14VLGS" USING G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLGS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(4).
       PROCEDURE DIVISION USING M.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14VLGS.
       END PROGRAM S14VLG.
