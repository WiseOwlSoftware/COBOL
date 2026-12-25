      *>--- conformance-case
      *> id: c13d-occurs-key-class-object
      *> rules: [SR-13.18.38.3-8, 2014-SR-13.18.38.2-8,
      *>     2002-SR-13.16.36.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-key-class-object-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR8: the KEY phrase shall not be specified
      *> for a data item of class boolean, message-tag, object or
      *> pointer (§2002:13.16.36.2 SR8 names boolean, object and
      *> pointer). The key K is of class object; it stands in a
      *> strongly-typed type declaration, where an item of that class
      *> may stand in a group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D411.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
<<         05 T OCCURS 3 ASCENDING KEY IS K.
              10 K USAGE OBJECT REFERENCE.
              10 J PIC X.
       01  R TYPE ST.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
