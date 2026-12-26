      *>--- conformance-case
      *> id: set_condition_name_justified_and_edited
      *> rules: [GR-14.9.39.4-6, GR-14.9.39.4-7, 2014-GR-14.9.35.3-6,
      *>    2014-GR-14.9.35.3-7, SR-13.16.3-24, 2002-GR-14.8.35.3-5,
      *>    2002-GR-14.8.35.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR6 and GR7 (§2014:14.9.35.3 GR6 and GR7): the
      *> literal "is placed in the conditional variable according to the
      *> rules for the VALUE clause", and §2023:13.18.63.4 GR7 has
      *> "initialization is not affected by a JUSTIFIED clause and no
      *> editing takes place". J is JUSTIFIED, so AB and CD stand at its
      *> left end. E is alphanumeric-edited, and its literals hold the
      *> inserted character already. Fails if the SET statement is
      *> compiled as a MOVE of the literal: J is then [   AB] and [
      *> CD], E is [AB//C] and [EF//G].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETJUED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J PIC X(5) JUSTIFIED RIGHT.
          88 J-ON VALUE "AB" WHEN SET TO FALSE "CD".
       01 E PIC XX/XX.
          88 E-ON VALUE "AB/CD" WHEN SET TO FALSE "EF/GH".
       PROCEDURE DIVISION.
       MAIN-P.
           SET J-ON TO TRUE
           DISPLAY "[" J "]"
           SET J-ON TO FALSE
           DISPLAY "[" J "]"
           SET E-ON TO TRUE
           DISPLAY "[" E "]"
           SET E-ON TO FALSE
           DISPLAY "[" E "]"
           STOP RUN.
