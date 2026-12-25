*>--- conformance-case
*> id: redefines_target_not_a_message_tag
*> rules: [SR-13.18.44.3-14]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.44.3 SR14: "Data-name-2 shall not be of class
*> object, message-tag, or pointer, a strongly-typed group item,
*> or an item subordinate to a strongly-typed group item."
*> The control of message-tag-refused-redefines-target: the same
*> program with the violation removed (the redefined item is
*> alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C057.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(8).
       01 U REDEFINES T PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM C5C057.
