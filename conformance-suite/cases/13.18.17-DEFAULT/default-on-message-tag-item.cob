*>--- conformance-case
*> id: default-on-message-tag-item
*> rules: [SR-13.18.17.3-1]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.17.3 SR1: "The subject of the entry shall not be of class index, message-tag, object, or pointer."
IDENTIFICATION DIVISION.
PROGRAM-ID. DEFMES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M USAGE MESSAGE-TAG DEFAULT NULL.
PROCEDURE DIVISION.
    CONTINUE.
    STOP RUN.
