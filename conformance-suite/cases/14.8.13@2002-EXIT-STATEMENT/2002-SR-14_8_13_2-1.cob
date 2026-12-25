      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-1
      *> rules: [1985-SR-VI.6.14.3-1, 2002-SR-14.8.13.2-1,
      *>    2014-SR-14.9.13.2-1, SR-14.9.14.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-14_8_13_2-1-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR1 (§2014:14.9.13.2 SR1, §2002:14.8.13.2 SR1,
      *> §1985:VI.6.14.3 SR1): the EXIT statement shall appear in a
      *> sentence by itself. On the marked line it shares its sentence
      *> with a DISPLAY. Fails if that sentence is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITTST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 THRU P2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P1".
       P2.
<<         DISPLAY "P2" EXIT.
