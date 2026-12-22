      *>--- conformance-case
      *> id: pb7895-condition-name-brought-into-a-strong-type
      *> rules: [SR-13.18.63.3-1, 2002-SR-13.16.61.2-1,
      *>    2014-SR-13.18.63.2-1, GR-13.18.57.4-1,
      *>    2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7895. A refusal:
      *> pb7895-content-entry-brought-into-a-strong-type with a
      *> condition-name entry. §2023:13.16.3 SR24 g) excludes it as
      *> well.
      *> Control: pb7895_content_entry_of_a_group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7895D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TW TYPEDEF.
          05 G1.
             88 IS-XX VALUE "XX".
             10 F1 PIC X(2).
       01 TS TYPEDEF STRONG.
          05 H TYPE TW.
       01 S TYPE TS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
