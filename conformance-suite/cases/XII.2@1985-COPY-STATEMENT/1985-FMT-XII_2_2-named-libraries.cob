      *>--- conformance-case
      *> id: 1985-FMT-XII_2_2-named-libraries
      *> rules: [1985-FMT-XII.2.2, 1985-SR-XII.2.3-1,
      *>    1985-GR-XII.1.2-p2, 1985-SR-IV.4.3.8.1-L2.7,
      *>    1985-SR-IV.4.3.8.1-4, 1985-SR-IV.4.3.8.1-L2.3]
      *> accept: [85]
      *> libraries: {ALTLIB: [ALTMSG.cpy], OTHERLIB: [ALTMSG.cpy]}
      *> source-format: fixed
      *>---
      *> §1985:XII.2.2 writes the COPY statement with the phrase
      *> "{OF|IN} library-name-1": exactly one of OF or IN names the
      *> library. §1985:XII.2.3 SR1 (cite.py --check: OK): "If more than
      *> one COBOL library is available during compilation, text-name-1
      *> must be qualified by library-name-1 identifying the COBOL
      *> library in which the text associated with text-name-1 resides."
      *> §1985:XII.2.4 GR2 (cite.py --check: OK): "the library text
      *> associated with text-name-1 is copied into the source program".
      *> Making a library available is an external specification the
      *> standard allows (§1985:I.1.5.2.4, cite.py --check: OK: "An
      *> implementation may require specifications outside the source
      *> program to interface with the operating environment"); the
      *> harness makes the two libraries of this test available, each
      *> holding a text named ALTMSG: ALTLIB's is DISPLAY "FROM ALTLIB",
      *> OTHERLIB's is DISPLAY "FROM OTHERLIB".
      *> Derivation: both libraries are available, so each COPY names
      *> its library, with OF or with IN alike, and copies that
      *> library's ALTMSG: the program shows FROM ALTLIB, FROM ALTLIB,
      *> FROM OTHERLIB, FROM OTHERLIB.
      *> How it can fail: a compiler that refuses OF or IN, that takes
      *> the library-name for another word, or that copies the text of
      *> the wrong library (the first one it finds).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYNAMED.
       PROCEDURE DIVISION.
       P1.
           COPY ALTMSG OF ALTLIB.
           COPY ALTMSG IN ALTLIB.
           COPY ALTMSG OF OTHERLIB.
           COPY ALTMSG IN OTHERLIB.
           STOP RUN.
