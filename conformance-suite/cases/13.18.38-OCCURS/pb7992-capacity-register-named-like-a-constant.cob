      *>--- conformance-case
      *> id: pb7992-capacity-register-named-like-a-constant
      *> rules: [SR-13.18.38.3-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.3 SR30 (§2014:13.18.38.2 SR30): "Data-name-3
      *> shall not be defined elsewhere in the source element." KON is a
      *> constant-name. §2023:8.3.2.2 lets a constant-name and a data-name
      *> be one word, but the constant entry defines the word: COBOL1523.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KON CONSTANT AS 5.
       01  G.
           05  T PIC X OCCURS DYNAMIC CAPACITY IN KON FROM 1 TO 4.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(1)
           STOP RUN.
