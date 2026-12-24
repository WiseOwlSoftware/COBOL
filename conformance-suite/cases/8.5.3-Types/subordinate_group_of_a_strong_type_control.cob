      *>--- conformance-case
      *> id: subordinate_group_of_a_strong_type_control
      *> rules: [GR-8.5.3.1-p3, 2014-GR-8.5.3-p3, 2002-GR-8.5.3-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 (§2002:8.5.3 and §2014:8.5.3 likewise): a typed
      *> group item is strongly typed when "The item is subordinate to
      *> a group item described with the TYPE clause that references a
      *> type declaration specifying the STRONG phrase."
      *> The control of the refusal of another sender for such a group:
      *> SUBG OF S and SUBG OF U are the same subordinate item of one
      *> type declaration, so they are of the same type, and one is
      *> moved to the other.
      *> Fails if the MOVE is refused or moves nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1STSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUT-T TYPEDEF STRONG.
           05  SUBG.
               10  SX PIC X(2).
       01  S TYPE OUT-T.
       01  U TYPE OUT-T.
       01  PLAIN-G.
           05  PX PIC X(2) VALUE "AB".
       01  X PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE PX TO SX OF S
           MOVE "--" TO SX OF U
           MOVE SUBG OF S TO SUBG OF U
           MOVE SX OF U TO X
           DISPLAY X
           STOP RUN.
