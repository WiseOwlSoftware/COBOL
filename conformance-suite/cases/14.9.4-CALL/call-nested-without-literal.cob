      *>--- conformance-case
      *> id: call-nested-without-literal
      *> rules: [SR-14.9.4.3-15, 2014-SR-14.9.4.2-15,
      *>    2002-SR-14.8.4.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-call-as-nested-identifier-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR15: "If the NESTED phrase is specified,
      *> literal-1 shall be specified." The general format has the
      *> name and AS in brackets, so it allows CALL NESTED, and this
      *> rule alone refuses it. Fails if the marked line is accepted,
      *> as by a compiler that looks only for an identifier in the
      *> place of literal-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLNSTNL.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLNSTNLI.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM CALLNSTNLI.
       END PROGRAM CALLNSTNL.
