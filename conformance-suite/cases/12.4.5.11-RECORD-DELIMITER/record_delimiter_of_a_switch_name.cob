      *>--- conformance-case
      *> id: record_delimiter_of_a_switch_name
      *> rules: [SR-12.4.5.11.3-2, 2014-SR-12.4.4.10.2-2,
      *>    2002-SR-12.3.4.11.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: record_delimiter_of_a_feature_name
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.11.3 SR2: "The implementor shall specify the names
      *> available for use as feature-name-1" (§2014:12.4.4.10.2 SR2 and
      *> §2002:12.3.4.11.2 SR2 likewise). The word here is a
      *> switch-name, and "Within an implementation, a given
      *> system-name shall not belong to more than one of the following
      *> types of system-names: device-name, feature-name, and
      *> switch-name" (§2023:8.3.2.3.1, §2014:8.3.1.1.2 and
      *> §2002:8.3.1.1.2 likewise), so no implementation has it among
      *> those names. The control writes a feature-name.
      *> Fails if a word that is no feature-name is taken for one with
      *> no diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSWNAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDSWNAM.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             RECORD DELIMITER IS SUITE-SWITCH.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON REC-SIZE.
       01  R PIC X(8).
       WORKING-STORAGE SECTION.
       01  REC-SIZE PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ABC" TO R
           MOVE 3 TO REC-SIZE
           WRITE R
           CLOSE F
           STOP RUN.
