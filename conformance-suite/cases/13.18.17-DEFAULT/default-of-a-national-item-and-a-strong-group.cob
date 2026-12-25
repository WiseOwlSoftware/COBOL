      *>--- conformance-case
      *> id: default-of-a-national-item-and-a-strong-group
      *> rules: [2002-GR-13.16.16.3-1, 2014-GR-13.18.17.3-1,
      *>    GR-13.18.17.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.3 GR1 (§2014:13.18.17.3 GR1, §2023:13.18.17.4
      *> GR1): a default value is established a) for an elementary item
      *> that "is implicitly or explicitly of usage display or national
      *> and contains all spaces" and b) for a strongly-typed group if
      *> all its elementary items are of usage display and contain all
      *> spaces. "The data item itself remains unchanged."
      *> The DESTINATION clause shows the value that the statement uses.
      *> N is a national item, S a strongly-typed group. With spaces
      *> each gives its default value, with another content that
      *> content.
      *> GM is an alphanumeric group with a national item. It holds
      *> spaces only, but not all its elementary items are of usage
      *> display, so b) does not hold: the DESTINATION item gets the
      *> content, whose first two characters are spaces, not ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFLTNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05  P1 PIC X(2).
           05  P2 PIC X(2).
       01  DV TYPE ST.
       01  DS TYPE ST.
       01  DN PIC N(2).
       01  N PIC N(2) DEFAULT N"XY" DESTINATION DN.
       01  S TYPE ST DEFAULT DV DESTINATION DS.
       01  DM PIC X(4) VALUE "----".
       01  GM DEFAULT "ABCD" DESTINATION DM.
           05  GMX PIC XX.
           05  GMN PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO P1 OF DV
           MOVE "CD" TO P2 OF DV
           MOVE SPACES TO N P1 OF S P2 OF S
           PERFORM SHOW-P
           MOVE N"Q " TO N
           MOVE "Z" TO P2 OF S
           PERFORM SHOW-P
           MOVE SPACES TO GMX GMN
           VALIDATE GM
           EVALUATE DM (1:2)
               WHEN SPACES DISPLAY "MIXED CONTENT"
               WHEN "AB" DISPLAY "MIXED DEFAULT"
               WHEN OTHER DISPLAY "MIXED NOT MOVED"
           END-EVALUATE
           STOP RUN.
       SHOW-P.
           MOVE N"--" TO DN
           MOVE "--" TO P1 OF DS P2 OF DS
           VALIDATE N
           VALIDATE S
           IF DN = N"XY" DISPLAY "NATIONAL DEFAULT" END-IF
           IF DN = N"Q " DISPLAY "NATIONAL CONTENT" END-IF
           IF N = N"XY" DISPLAY "ITEM CHANGED" END-IF
           DISPLAY "GROUP [" P1 OF DS P2 OF DS "]".
