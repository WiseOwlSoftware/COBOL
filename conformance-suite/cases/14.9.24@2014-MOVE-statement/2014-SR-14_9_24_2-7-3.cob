      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-7-3
      *> rules: [2014-SR-14.9.24.2-7, 2002-SR-14.8.24.2-7,
      *>    SR-14.9.25.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_24_2-7-legal-2
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.2 SR7: "Any figurative constant for which the
      *> associated character or characters are not boolean characters
      *> shall not be moved to a boolean data item."
      *> §2002:14.8.24.2 SR7 and §2023:14.9.25.3 SR7 are the same.
      *> Of the characters of ALL "12" the first is a boolean character
      *> and the second is not. Fails if only SPACE is refused, or only
      *> the first character is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVALL12B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE ALL "12" TO B.
           STOP RUN.
