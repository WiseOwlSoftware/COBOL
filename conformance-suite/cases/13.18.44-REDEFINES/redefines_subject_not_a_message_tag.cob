*>--- conformance-case
*> id: redefines_subject_not_a_message_tag
*> rules: [SR-13.18.44.3-12]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.44.3 SR12: "The REDEFINES clause shall not be
*> specified for a data item of class object, message-tag, or
*> pointer or a strongly-typed group item."
*> The control of message-tag-refused-redefines-subject: the same
*> program with the violation removed (the redefining item is
*> alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C053.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC X(8).
       01 T REDEFINES U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM C5C053.
