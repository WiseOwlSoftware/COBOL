      *>--- conformance-case
      *> id: pb5577-invalid-pointer-subject
      *> rules: [2002-SR-13.16.29.2-1, 2014-SR-13.18.31.2-1,
      *>    SR-13.18.31.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-invalid-pointer-subject-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.31.3 SR1 (§2002:13.16.29.2 SR1): "The subject
      *> of the entry shall not be of class index, message-tag, object,
      *> or pointer." A pointer item with an INVALID clause is refused
      *> (COBOL9097) whether or not a VALIDATE statement reaches it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577IP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
<<     01 WS-P USAGE POINTER INVALID WHEN WS-FLAG = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
