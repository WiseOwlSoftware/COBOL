      *>--- conformance-case
      *> id: initialize_replacing_message_tag_by_item
      *> rules: [SR-14.9.20.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of initialize-replacing-message-tag-by-literal: the
      *> MESSAGE-TAG phrase with identifier-2 (§2023:14.9.20.3 SR3). T1
      *> takes the content of T2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIMTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 USAGE MESSAGE-TAG.
       01  T2 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE T1 REPLACING MESSAGE-TAG DATA BY T2
           IF T1 = T2
               DISPLAY "SAME TAG"
           END-IF
           STOP RUN.
