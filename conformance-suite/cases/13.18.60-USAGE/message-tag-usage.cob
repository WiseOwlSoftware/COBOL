*>--- conformance-case
*> id: message-tag-usage
*> rules: [GR-13.18.60.4-9, GR-13.18.63.4-4, FMT-13.18.60.2, GR-8.4.3.10.4-4,
*>    GR-A.2-19]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
      *> kb/Work PB4740 - USAGE MESSAGE-TAG (ISO 13.18.60.4 GR9; the message-tag class of 8.5.2.1 Table 2).
      *> GR9: "The MESSAGE-TAG clause specifies that a data item is a message-tag data item and contains an
      *> implementor-defined value that identifies a message and a server or requestor. The class and category
      *> of a message-tag data item are message-tag." (cite.py --check 13.18.60.4 OK, General rules 9.)
      *> 13.18.63.4 GR4: "data items of class message-tag, class object, and class pointer are initialized to
      *> null" (cite.py --check 13.18.63.4 OK, General rules 4), so a message tag that no statement has touched
      *> is NULL: the relation condition `T1 = NULL` (8.8.4.2.1 item 9; 8.4.3.10.3 SR1 b) is true.
      *> A message tag is declarable at level 1 and inside a strongly-typed group (13.18.60.3 SR14); both are here.
      *> A strongly-typed group's items are initialized the same way, so the tag inside G1 is NULL too.
      *> The size of a tag is the implementor's (Annex A.1 item 212), so none is displayed. What the clauses fix is that
      *> the group holds the tag beside its other two items: it has at least the bytes of the tag and 3 + 2 more.
      *> Fails if a tag starts with another value than NULL, or if it has no place in its group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGUSAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(3).
          05 TGT USAGE MESSAGE-TAG.
          05 TGB PIC 9(2).
       01 G1 TYPE TG.
       01 T1 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           IF T1 = NULL
              DISPLAY "T1 IS NULL"
           ELSE
              DISPLAY "T1 NOT NULL"
           END-IF
           IF TGT OF G1 = NULL
              DISPLAY "TGT IS NULL"
           ELSE
              DISPLAY "TGT NOT NULL"
           END-IF
           IF FUNCTION BYTE-LENGTH(G1) < FUNCTION BYTE-LENGTH(T1) + 5
              DISPLAY "GROUP TOO SMALL"
           ELSE
              DISPLAY "GROUP HOLDS THE TAG"
           END-IF
           STOP RUN.
       END PROGRAM MSGTAGUSAGE.
