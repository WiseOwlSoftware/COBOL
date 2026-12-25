      *>--- conformance-case
      *> id: copy-unqualified-with-two-libraries-85
      *> rules: [1985-SR-XII.2.3-1, 1985-SR-IV.4.3.8.1-L2.7]
      *> flag: {kind: syntax, at: [85]}
      *> control: copy-unqualified-with-two-libraries-85-control
      *> files: [ALTMSG.cpy]
      *> libraries: {ALTLIB: [ALTMSG.cpy], OTHERLIB: [ALTMSG.cpy]}
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR1: "If more than one COBOL library is
      *> available during compilation, text-name-1 must be qualified by
      *> library-name-1 identifying the COBOL library in which the text
      *> associated with text-name-1 resides."
      *> Beside the default library, ALTLIB and OTHERLIB are available,
      *> and each of the three holds a text ALTMSG. The marked COPY
      *> statement names no library; the other names its library, as
      *> both of the control do.
      *> Fails if the text of the default library, or of the first
      *> library that holds it, is taken in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYUNQ2.
       PROCEDURE DIVISION.
       P1.
<<         COPY ALTMSG.
           COPY ALTMSG OF OTHERLIB.
           STOP RUN.
