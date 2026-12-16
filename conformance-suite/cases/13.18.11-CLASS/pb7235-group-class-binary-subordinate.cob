      *>--- conformance-case
      *> id: pb7235-group-class-binary-subordinate
      *> rules: [GR-13.18.11.4-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.11.4 GR4 applies GR3, "each character of the
      *> value of the data item", to each subordinate elementary item of
      *> the group. A BINARY item holds no characters for the class
      *> condition's rules (§2023:8.8.4.4.4 GR3) to read, so a VALIDATE
      *> that reaches one is refused by name (COBOL7363), never validated
      *> in part.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235GB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G         CLASS IS ALPHABETIC.
               10  G-X   PIC X.
               10  G-B   PIC 9(4) BINARY.
       PROCEDURE DIVISION.
           VALIDATE G
           STOP RUN.
