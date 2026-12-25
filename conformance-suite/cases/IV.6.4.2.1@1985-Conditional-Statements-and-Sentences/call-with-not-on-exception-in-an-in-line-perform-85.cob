      *>--- conformance-case
      *> id: call-with-not-on-exception-in-an-in-line-perform-85
      *> rules: [1985-GR-IV.6.4.2.1.1-8, 1985-GR-IV.6.4.2.1.1.1-7]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: 1985-GR-IV_6_4_2_1_1-8-control
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR8: "A CALL statement that specifies the ON
      *> OVERFLOW, ON EXCEPTION, or NOT ON EXCEPTION phrase." is a
      *> conditional statement. An imperative statement "is a
      *> conditional statement that is delimited by its explicit scope
      *> terminator" (§1985:IV.6.4.2.3.1), and in an in-line PERFORM
      *> only imperative-statement-1 may stand (§1985:VI.6.21.2). The
      *> marked statement has the NOT ON EXCEPTION phrase and no
      *> END-CALL, so it is not an imperative statement. Fails if the
      *> CALL with the NOT ON EXCEPTION phrase is taken for one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLNOEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           STOP RUN.
       CALL-PARA.
           PERFORM 1 TIMES
<<             CALL "CLNONE" NOT ON EXCEPTION CONTINUE
           END-PERFORM.
