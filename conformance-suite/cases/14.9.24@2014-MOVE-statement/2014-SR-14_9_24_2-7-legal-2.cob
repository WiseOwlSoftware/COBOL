      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-7-legal-2
      *> rules: [2014-SR-14.9.24.2-7, 2002-SR-14.8.24.2-7,
      *>    SR-14.9.25.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.2 SR7: "Any figurative constant for which the
      *> associated character or characters are not boolean characters
      *> shall not be moved to a boolean data item."
      *> §2002:14.8.24.2 SR7 and §2023:14.9.25.3 SR7 are the same.
      *> The characters of ALL "10" and of ZERO are boolean characters,
      *> so both may be moved: 1010 and 0000 in four positions. Fails
      *> if a figurative constant ALL of an alphanumeric literal is
      *> refused for its class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVALL10B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       01  B-E PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "10" TO B.
           MOVE B TO B-E
           DISPLAY "[" B-E "]".
           MOVE ZERO TO B.
           MOVE B TO B-E
           DISPLAY "[" B-E "]".
           STOP RUN.
