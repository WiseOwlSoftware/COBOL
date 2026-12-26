      *>--- conformance-case
      *> id: copy-unqualified-text-in-one-library-85-control
      *> rules: [1985-SR-XII.2.3-1]
      *> accept: [85]
      *> libraries: {ALTLIB: [ONEMSG.cpy], OTHERLIB: [TWOMSG.cpy]}
      *> source-format: fixed
      *>---
      *> The control of
      *> copy-unqualified-text-in-one-library-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7CPYONEC.
       PROCEDURE DIVISION.
       P1.
           COPY ONEMSG OF ALTLIB.
           COPY TWOMSG OF OTHERLIB.
           STOP RUN.
