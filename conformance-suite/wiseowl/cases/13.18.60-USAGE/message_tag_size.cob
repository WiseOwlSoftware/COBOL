      *>--- conformance-case
      *> id: message_tag_size
      *> rules: [GR-13.18.60.4-9, DOC-A.1-212]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:A.1 item 212 leaves the size of a message-tag data item to
      *> the implementor (docs/conformance, DOC-A.1-212): 8 bytes here, as
      *> for every item of class pointer and class object (DOC-A.1-210).
      *> The strongly-typed group has 3 + 8 + 2 = 13.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TG IS TYPEDEF STRONG.
           05  TGA PIC X(3).
           05  TGT USAGE MESSAGE-TAG.
           05  TGB PIC 9(2).
       01  G1 TYPE TG.
       01  T1 USAGE MESSAGE-TAG.
       01  BLEN PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH (T1) TO BLEN
           DISPLAY "TAG BYTES " BLEN
           MOVE FUNCTION BYTE-LENGTH (G1) TO BLEN
           DISPLAY "GROUP BYTES " BLEN
           STOP RUN.
