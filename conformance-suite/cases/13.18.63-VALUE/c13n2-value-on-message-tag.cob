      *>--- conformance-case
      *> id: c13n2-value-on-message-tag
      *> rules: [SR-13.18.63.3-9]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13n2-value-on-message-tag-ok
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR9: "The VALUE clause shall not be specified if
      *> a USAGE clause with a phrase of FUNCTION-POINTER, MESSAGE-TAG,
      *> OBJECT-REFERENCE, or PROGRAM-POINTER is also specified."
      *> The phrase is MESSAGE-TAG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2VMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 M USAGE MESSAGE-TAG VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
