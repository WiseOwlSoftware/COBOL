      *>--- conformance-case
      *> id: perform-until-exit-two-levels-under-varying
      *> rules: [SR-14.9.28.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-until-exit-two-levels-under-varying-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be
      *> specified in a PERFORM statement with or under a PERFORM
      *> statement with the VARYING phrase". Another PERFORM statement,
      *> with the TIMES phrase, stands between the two.
      *> Fails if only the PERFORM statement that directly contains the
      *> marked one is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 2
               PERFORM 1 TIMES
<<                 PERFORM UNTIL EXIT
                       DISPLAY "P"
                       EXIT PERFORM
                   END-PERFORM
               END-PERFORM
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
