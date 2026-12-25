      *>--- conformance-case
      *> id: usage_pointer_item_without_condition_name
      *> rules: [SR-13.18.60.3-11, 2014-SR-13.18.60.2-11,
      *>    2002-SR-13.16.58.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR11: "An elementary data item of class
      *> index, message-tag, object, or pointer shall not be a
      *> conditional variable."
      *> The control of usage-condition-name-on-pointer-item: the same
      *> program with the violation removed (no condition-name follows
      *> the item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C031.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
