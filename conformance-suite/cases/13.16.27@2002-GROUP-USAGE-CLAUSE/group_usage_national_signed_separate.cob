      *>--- conformance-case
      *> id: group_usage_national_signed_separate
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR3: "When the NATIONAL phrase is specified,
      *> USAGE NATIONAL is implied for the subject of the entry. A
      *> USAGE clause shall not be explicitly specified for the subject
      *> of the entry, but USAGE NATIONAL may be implicitly specified.
      *> All elementary items subordinate to the subject of the entry
      *> shall be explicitly or implicitly described as usage national.
      *> Any signed numeric data items shall be described with the SIGN
      *> IS SEPARATE clause. All subordinate group items shall be
      *> explicitly or implicitly described as GROUP-USAGE NATIONAL."
      *> The control of g2-gu-ws-national-signed-not-separate: the same
      *> program with the violation removed (the signed item has SIGN
      *> IS SEPARATE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C089.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           10 N PIC S9(3) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
