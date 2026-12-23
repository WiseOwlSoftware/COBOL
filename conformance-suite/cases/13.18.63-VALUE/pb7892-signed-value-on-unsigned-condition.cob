      *>--- conformance-case
      *> id: pb7892-signed-value-on-unsigned-condition
      *> rules: [SR-13.18.63.3-3, 2002-SR-13.16.61.2-3,
      *>    2014-SR-13.18.63.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7892. A refusal: "If a signed numeric literal is
      *> specified, the subject of the entry shall be a signed numeric
      *> data item." (§2002:13.16.61.2 SR3, §2014:13.18.63.2 SR3; at
      *> COBOL-85 §1985:VI.5.15.3 SR2.) N has no sign, and the message
      *> names the one subject these editions admit; a numeric-edited
      *> item with a sign is an addition of 2023.
      *> Control: pb7892_signed_value_subjects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7892A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
          88 NEG VALUE -5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
