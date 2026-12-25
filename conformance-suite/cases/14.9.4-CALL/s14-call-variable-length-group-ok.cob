      *>--- conformance-case
      *> id: s14-call-variable-length-group-ok
      *> rules: [2014-SR-14.9.4.2-12, SR-14.9.4.3-12]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of s14-call-variable-length-group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 D PIC X DYNAMIC LENGTH.
       01 H.
          02 E PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14VLGS-C" USING H
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLGS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(4).
       PROCEDURE DIVISION USING M.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14VLGS-C.
       END PROGRAM S14VLG-C.
