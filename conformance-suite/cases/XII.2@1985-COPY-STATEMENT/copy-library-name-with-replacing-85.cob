      *>--- conformance-case
      *> id: copy-library-name-with-replacing-85
      *> rules: [1985-FMT-XII.2.2]
      *> accept: [85]
      *> libraries: {ALTLIB: [ALTMSG.cpy], OTHERLIB: [ALTMSG.cpy]}
      *> source-format: fixed
      *>---
      *> §1985:XII.2.2: the OF or IN phrase and the REPLACING phrase
      *> are two optional parts of one COPY statement, written in this
      *> order. §1985:XII.2.4 GR3: "If the REPLACING phrase is
      *> specified the library text is copied and each properly matched
      *> occurrence of pseudo-text-1, identifier-1, word-1, and
      *> literal-1 in the library text is replaced by the corresponding
      *> pseudo-text-2, identifier-2, word-2, or literal-2."
      *> The text ALTMSG of ALTLIB is DISPLAY "FROM ALTLIB", that of
      *> OTHERLIB is DISPLAY "FROM OTHERLIB". Each COPY names its
      *> library and replaces the literal of that library's text, once
      *> after OF and once after IN.
      *> Fails if REPLACING may only follow the text-name, if it is
      *> ignored after a library-name, or if the text of the other
      *> library, which has no such literal, is copied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYLBREP.
       PROCEDURE DIVISION.
       P1.
           COPY ALTMSG OF ALTLIB
               REPLACING "FROM ALTLIB" BY "NEW ALTLIB".
           COPY ALTMSG IN OTHERLIB
               REPLACING "FROM OTHERLIB" BY "NEW OTHERLIB".
           STOP RUN.
