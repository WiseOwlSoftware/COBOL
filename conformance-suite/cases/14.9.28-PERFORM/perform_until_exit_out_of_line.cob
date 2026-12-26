      *>--- conformance-case
      *> id: perform_until_exit_out_of_line
      *> rules: [GR-14.9.28.4-11, SR-14.9.28.3-8, FMT-14.9.28.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR11: "If the until-phrase with the EXIT
      *> reserved word is specified, execution proceeds exactly as if
      *> the same PERFORM statement were coded but with condition-1
      *> specified except that condition-1 never evaluates as true."
      *> The rule stands under FORMATS 1 AND 2; this PERFORM statement
      *> is an out-of-line one. P1 is performed until it ends the run
      *> in its third pass: neither the statement after the PERFORM nor
      *> the paragraph after P1 is reached. Also the control of
      *> perform-until-exit-out-of-line-with-test-before,
      *> -with-test-after and -with-varying.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUEOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM P1 UNTIL EXIT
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
