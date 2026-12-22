      *>--- conformance-case
      *> id: pb7895-content-entry-of-a-strong-group
      *> rules: [SR-13.18.63.3-1, 2002-SR-13.16.61.2-1,
      *>    2014-SR-13.18.63.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7895. A refusal: "The subject of the entry shall not
      *> be a strongly-typed group item" (§2002:13.16.61.2 SR1;
      *> §2014:13.18.63.2 SR1 and §2023:13.18.63.3 SR1 add the
      *> variable-length group), one of the syntax rules of all formats
      *> of the VALUE clause. The level 88 entry of G1 has the
      *> content-validation format, whose condition-name is optional,
      *> and G1 is a group of the strong type TS.
      *> Control: pb7895_content_entry_of_a_group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7895A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 G1.
             88 VALUE "XX" IS INVALID.
             10 F1 PIC X(2).
       01 S TYPE TS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
