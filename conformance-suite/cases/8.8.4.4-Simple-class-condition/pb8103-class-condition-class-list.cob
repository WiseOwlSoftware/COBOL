      *>--- conformance-case
      *> id: pb8103-class-condition-class-list
      *> rules: [SR-8.8.4.4.3-1, 2002-SR-8.8.4.1.3.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb8103-class-condition-class-list-control
      *>---
      *> 2002:8.8.4.1.3.2 SR1: "Identifier-1 shall not reference a data
      *> item of class index, object, or pointer." 2014:8.8.4.1.3.2 SR1
      *> adds the variable-length group. Neither names class message-tag,
      *> which is COBOL-2023's (kb/Work PB8103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8103T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
<<         IF P IS NUMERIC DISPLAY "Y" END-IF
           STOP RUN.
