      *>--- conformance-case
      *> id: external_names_of_basic_letters
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>    2002-SR-13.16.20.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR2, §2014:13.18.22.2 SR2 and
      *> §2002:13.16.20.2 SR2: two entries with the EXTERNAL clause
      *> have different externalized names. Here they differ in a
      *> digit and have basic letters only.
      *> The control of external-names-in-two-cases and of
      *> external-names-in-two-cases-2002.
      *> Fails if two such entries on one line are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTCTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CAFE-1 PIC X EXTERNAL. 01 CAFE-2 PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
