      *>--- conformance-case
      *> id: copy-unqualified-text-in-one-library-85
      *> rules: [1985-SR-XII.2.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: copy-unqualified-text-in-one-library-85-control
      *> files: [ONEMSG.cpy]
      *> libraries: {OTHERLIB: [TWOMSG.cpy]}
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR1: "If more than one COBOL library is
      *> available during compilation, text-name-1 must be qualified by
      *> library-name-1 identifying the COBOL library in which the text
      *> associated with text-name-1 resides."
      *> OTHERLIB is available beside the default library. Its one text is
      *> TWOMSG; ONEMSG resides in the default library alone, so its name
      *> is not ambiguous, but the marked COPY statement names no library
      *> for it. The control takes ONEMSG from a library it names.
      *> Fails if a text-name is refused only where more than one library
      *> holds a text of that name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7CPYONE.
       PROCEDURE DIVISION.
       P1.
<<         COPY ONEMSG.
           COPY TWOMSG OF OTHERLIB.
           STOP RUN.
