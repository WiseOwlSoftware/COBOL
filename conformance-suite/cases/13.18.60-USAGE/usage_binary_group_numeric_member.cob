*>--- conformance-case
*> id: usage_binary_group_numeric_member
*> rules: [SR-13.18.60.3-3, 2014-SR-13.18.60.2-3,
*>    2002-SR-13.16.58.2-3]
*> accept: {from: 2002}
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2023:13.18.60.3 SR3: "An elementary data item whose
*> declaration contains, or an elementary data item subordinate
*> to a group item whose declaration contains, a USAGE clause
*> specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL shall be
*> specified only with a picture character-string that describes
*> a numeric item."
*> The control of pb3682-typedef-usage-binary-over-alphanumeric:
*> the same program with the violation removed (the member of the
*> binary group has a numeric picture).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C005.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE BINARY.
          05 A PIC 9.
       PROCEDURE DIVISION.
           STOP RUN.
