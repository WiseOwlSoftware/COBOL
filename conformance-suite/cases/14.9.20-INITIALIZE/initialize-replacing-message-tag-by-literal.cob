      *>--- conformance-case
      *> id: initialize-replacing-message-tag-by-literal
      *> rules: [SR-14.9.20.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: initialize_replacing_message_tag_by_item
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR3: "For each DATA-POINTER, FUNCTION-POINTER,
      *> MESSAGE-TAG, OBJECT-REFERENCE, or PROGRAM-POINTER phrase
      *> specified as the category-name in the REPLACING phrase,
      *> identifier-2 shall be specified."
      *> The marked MESSAGE-TAG phrase has a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIMTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 USAGE MESSAGE-TAG.
       01  T2 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INITIALIZE T1 REPLACING MESSAGE-TAG DATA BY "A"
           IF T1 = T2
               DISPLAY "SAME TAG"
           END-IF
           STOP RUN.
