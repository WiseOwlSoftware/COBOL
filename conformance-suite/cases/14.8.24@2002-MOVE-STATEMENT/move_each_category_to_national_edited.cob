      *>--- conformance-case
      *> id: move_each_category_to_national_edited
      *> rules: [2002-SR-14.8.24.2-8, 2014-SR-14.9.24.2-10,
      *>    SR-14.9.25.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.2 SR8, Table 17 (§2014:14.9.24.2 SR10, Table 17,
      *> §2023:14.9.25.3 SR10, Table 16): in the column National,
      *> National-edited the table has Yes for each sender of this
      *> program. The receiver is PIC NNBN: the first three characters
      *> of the sender, left aligned, with a space inserted before the
      *> third. The boolean and the integer sender give their digits,
      *> the edited senders their characters: "A B" gives A, space,
      *> the inserted space and B; "  4.75" gives two spaces, the
      *> inserted one and 4.
      *> Each result is compared with a national literal, and OK is
      *> shown for the sender.
      *> Fails if one of the senders is refused for a national-edited
      *> receiver, or the receiver is not edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVTONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SA   PIC A(3)   VALUE "ABC".
       01 SX   PIC X(3)   VALUE "1Z3".
       01 SXE  PIC XBX    VALUE "A B".
       01 SB   PIC 1(3)   VALUE B"101".
       01 SN   PIC N(3)   VALUE N"456".
       01 SNE  PIC NBN    VALUE N"C D".
       01 SI   PIC 9(3)   VALUE 123.
       01 SE   PIC ZZ9.99 VALUE "  4.75".
       01 RNE  PIC NNBN.
       01 V    PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SA TO RNE
           IF RNE = N"AB C" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "ALPHABETIC " V "."
           MOVE SX TO RNE
           IF RNE = N"1Z 3" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "ALPHANUMERIC " V "."
           MOVE SXE TO RNE
           IF RNE = N"A  B" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "ALPHANUMERIC-EDITED " V "."
           MOVE SB TO RNE
           IF RNE = N"10 1" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "BOOLEAN " V "."
           MOVE SN TO RNE
           IF RNE = N"45 6" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "NATIONAL " V "."
           MOVE SNE TO RNE
           IF RNE = N"C  D" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "NATIONAL-EDITED " V "."
           MOVE SI TO RNE
           IF RNE = N"12 3" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "INTEGER " V "."
           MOVE SE TO RNE
           IF RNE = N"   4" MOVE "OK" TO V ELSE MOVE "BAD" TO V END-IF
           DISPLAY "NUMERIC-EDITED " V "."
           STOP RUN.
