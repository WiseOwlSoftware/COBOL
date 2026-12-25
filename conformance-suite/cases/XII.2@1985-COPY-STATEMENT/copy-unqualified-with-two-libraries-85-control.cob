      *>--- conformance-case
      *> id: copy-unqualified-with-two-libraries-85-control
      *> rules: [1985-SR-XII.2.3-1]
      *> accept: [85]
      *> files: [ALTMSG.cpy]
      *> libraries: {ALTLIB: [ALTMSG.cpy], OTHERLIB: [ALTMSG.cpy]}
      *> source-format: fixed
      *>---
      *> The control of copy-unqualified-with-two-libraries-85: each
      *> COPY statement names its library, and the text comes from it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYUNQ2K.
       PROCEDURE DIVISION.
       P1.
           COPY ALTMSG OF ALTLIB.
           COPY ALTMSG OF OTHERLIB.
           STOP RUN.
