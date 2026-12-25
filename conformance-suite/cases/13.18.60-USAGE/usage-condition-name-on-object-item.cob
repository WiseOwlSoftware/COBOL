      *>--- conformance-case
      *> id: usage-condition-name-on-object-item
      *> rules: [SR-13.18.60.3-11, 2014-SR-13.18.60.2-11,
      *>    2002-SR-13.16.58.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_object_item_without_condition_name
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR11: "An elementary data item of class
      *> index, message-tag, object, or pointer shall not be a
      *> conditional variable."
      *> The condition-name is associated with a data item of class
      *> object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U006.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
<<         88  O-ONE VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
