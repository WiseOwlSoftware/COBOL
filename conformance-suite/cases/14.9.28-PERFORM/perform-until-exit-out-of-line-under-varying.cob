      *>--- conformance-case
      *> id: perform-until-exit-out-of-line-under-varying
      *> rules: [SR-14.9.28.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-until-exit-out-of-line-under-varying-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be
      *> specified in a PERFORM statement with or under a PERFORM
      *> statement with the VARYING phrase". The rule stands under
      *> FORMATS 1 AND 2; the marked statement is an out-of-line one.
      *> Fails if the statements that contain it are examined for an
      *> inline UNTIL EXIT only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 2
<<             PERFORM P1 UNTIL EXIT
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
       P1.
           DISPLAY "P"
           ADD 1 TO K
           IF K = 3
               STOP RUN
           END-IF.
