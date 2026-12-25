      *>--- conformance-case
      *> id: suite02-class-more-characters-than-set
      *> rules: [2002-SR-12.2.6.2-17, 2014-SR-12.3.6.2-17,
      *>    SR-12.3.7.3-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite02-class-more-characters-than-set-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR17b.5, §2014:12.3.6.2 SR17b.5 and
      *> §2023:12.3.7.3 SR17b.5: "The number of characters
      *> specified shall not exceed" that of the character set the IN
      *> phrase references. STANDARD-1 has 128 (ISO/IEC 646). THROUGH
      *> includes "the contiguous characters in the native character
      *> set" from the first to the last (GR12), also with IN: 256
      *> characters, each of them once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1
<<         CLASS C1 IS X"00" THRU X"FF" IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
