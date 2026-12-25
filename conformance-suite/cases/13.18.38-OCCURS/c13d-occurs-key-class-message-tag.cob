      *>--- conformance-case
      *> id: c13d-occurs-key-class-message-tag
      *> rules: [SR-13.18.38.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13d-occurs-key-class-message-tag-control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR8: the KEY phrase shall not be specified
      *> for a data item of class message-tag. The key K is a
      *> message-tag item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D434.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
<<         05 T OCCURS 3 ASCENDING KEY IS K.
              10 K USAGE MESSAGE-TAG.
              10 J PIC X.
       01  R TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
