*>--- conformance-case
*> id: value-on-item-of-object-type
*> rules: [SR-13.16.3-10, 2002-SR-13.14.2-10, 2014-SR-13.16.2-10]
*> source-format: free
*> portable: unverified
*>---
*> 13.16.3 SR10 (2002 13.14.2 SR10, 2014 13.16.2 SR10): the VALUE clause "shall not be specified for data items of class
*> index, message-tag, object, or pointer"; message-tag is in the 2023 rule alone. The class of V is that of its type
*> (13.18.57.4 GR1; 2002 13.16.55.3 GR1; 2014 13.18.57.3 GR1).
IDENTIFICATION DIVISION.
PROGRAM-ID. VALTOBJ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T TYPEDEF USAGE OBJECT REFERENCE.
01 V TYPE T VALUE "1".
PROCEDURE DIVISION.
    CONTINUE.
    STOP RUN.
