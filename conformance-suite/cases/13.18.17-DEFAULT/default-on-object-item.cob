*>--- conformance-case
*> id: default-on-object-item
*> rules: [SR-13.18.17.3-1, 2002-SR-13.16.16.2-1, 2014-SR-13.18.17.2-1]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.17.3 SR1 (2002 13.16.16.2 SR1, 2014 13.18.17.2 SR1): "The subject of the entry shall not be of class index,
*> object, or pointer"; the 2023 rule adds class message-tag.
IDENTIFICATION DIVISION.
PROGRAM-ID. DEFOBJ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE DEFAULT NULL.
PROCEDURE DIVISION.
    CONTINUE.
    STOP RUN.
