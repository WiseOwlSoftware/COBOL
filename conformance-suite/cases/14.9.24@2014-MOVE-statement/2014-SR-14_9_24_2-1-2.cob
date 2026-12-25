      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-1-2
      *> rules: [2014-SR-14.9.24.2-1, 2002-SR-14.8.24.2-1,
      *>    SR-14.9.25.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_24_2-1-2-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.2 SR1: "The class of identifier-1 or
      *> identifier-2 shall not be index, object, or pointer." The
      *> rule is SR1 of §2002:14.8.24.2, and of §2023:14.9.25.3, which
      *> adds the class message-tag.
      *> O, the receiving item, is of class object.
      *> Fails if only the class of the sending item is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOBJECTRECEIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 X PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
<<         MOVE X TO O
           STOP RUN.
