      *>--- conformance-case
      *> id: g2014-copy-library-text-word-65536
      *> rules: [SR-7.2.3.3-9, 2014-SR-7.2.2.2-11]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: g2014-copy-library-text-word-65536-control
      *> files: [G4CWB.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR9 - "The length of a text-word within
      *> pseudo-text and within library text shall be from 1
      *> through 65,535 character positions": the library text has
      *> a text-word of 65,536. Another rule forbids so long a
      *> literal too, and no other text-word can be so long, so no
      *> program breaks this part alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G4CWB.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY G4CWB.
           STOP RUN.
