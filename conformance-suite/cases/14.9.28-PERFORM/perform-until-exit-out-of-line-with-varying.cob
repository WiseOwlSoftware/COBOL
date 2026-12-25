      *>--- conformance-case
      *> id: perform-until-exit-out-of-line-with-varying
      *> rules: [SR-14.9.28.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform_until_exit_out_of_line
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be
      *> specified in a PERFORM statement with or under a PERFORM
      *> statement with the VARYING phrase or either the TEST BEFORE or
      *> TEST AFTER phrase". The rule stands under FORMATS 1 AND 2;
      *> this PERFORM statement is an out-of-line one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUEO3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
<<         PERFORM P1 VARYING N FROM 1 BY 1 UNTIL EXIT
           DISPLAY "NOT REACHED"
           STOP RUN.
       P1.
           ADD 1 TO N
           MOVE N TO N-E
           DISPLAY "PASS " N-E
           IF N = 3
               STOP RUN
           END-IF.
       P2.
           DISPLAY "FELL THROUGH".
