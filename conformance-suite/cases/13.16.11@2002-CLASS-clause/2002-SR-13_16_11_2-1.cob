      *>--- conformance-case
      *> id: 2002-SR-13_16_11_2-1
      *> rules: [2002-SR-13.16.11.2-1, 2014-SR-13.18.11.2-1,
      *>    SR-13.18.11.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.11.2 SR1 (§2014:13.18.11.2 SR1, §2023:13.18.11.3
      *> SR1): "The subject of the entry shall be of class alphabetic,
      *> alphanumeric, or national." WS-X is alphanumeric and WS-A
      *> alphabetic.
      *> Fails if the clause is refused on one of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) CLASS IS HEXDIG VALUE "1A9F".
       01 WS-A PIC A(3) CLASS IS HEXDIG VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           DISPLAY WS-A
           STOP RUN.
