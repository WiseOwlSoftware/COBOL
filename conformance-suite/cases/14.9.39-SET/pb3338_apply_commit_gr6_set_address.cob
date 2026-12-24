*>--- conformance-case
*> id: pb3338_apply_commit_gr6_set_address
*> rules: [SR-14.9.39.3-18]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.39.3 SR18: "Data-name-1 shall be a based data item."
*> The item is a linkage item that the APPLY COMMIT clause names. It is no based item (§2023:12.4.6.3.3 SR10 keeps a based
*> item out of the clause), so SET ADDRESS OF cannot give it an address.
*> address_of_a_commit_argument_changed has the change that a program can write, of the argument the item stands for.
*> Fails if the program is translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338G6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON LK-ITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC X(4) VALUE "BBBB".
       LINKAGE SECTION.
       01 LK-ITEM PIC X(4).
       PROCEDURE DIVISION USING LK-ITEM.
           SET ADDRESS OF LK-ITEM TO ADDRESS OF WS-B
           DISPLAY "UNREACHABLE"
           GOBACK.
