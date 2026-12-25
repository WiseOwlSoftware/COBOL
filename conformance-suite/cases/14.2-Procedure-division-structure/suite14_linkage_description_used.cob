      *>--- conformance-case
      *> id: suite14_linkage_description_used
      *> rules: [GR-14.2.3-11, 2014-GR-14.2.3-11, 2002-GR-14.1.3-11, 2002-SR-13.6.2-4,
      *>    2014-SR-13.7.2-4, SR-13.7.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.2.3 GR11: "At all times in the activated element,
      *> references to data-name-1 and to data-name-2 are resolved in
      *> accordance with their description in the linkage section."
      *> Data-name-1: ARG is one alphanumeric item of six characters in
      *> the calling program and a group of three in the called one,
      *> whose P, Q and R are its positions 1 to 2, 3 to 4 and 5 to 6;
      *> Q is numeric there. A store into Q changes positions 3 and 4
      *> of ARG alone. By content the same description is used, and
      *> ARG2 stays as it was.
      *> Data-name-2: the returning item RV is a group of an
      *> alphanumeric and a numeric item; the calling program receives
      *> its four characters in one alphanumeric item (§2014:14.8.2.1:
      *> an alphanumeric group item and an elementary item of category
      *> alphanumeric of the same length).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LNKDM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG  PIC X(6) VALUE "AB12CD".
       01  ARG2 PIC X(6) VALUE "EF78GH".
       01  RES  PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14LNKDS" USING BY REFERENCE ARG RETURNING RES
           DISPLAY "ARG  [" ARG "] RES [" RES "]"
           CALL "S14LNKDS" USING BY CONTENT ARG2 RETURNING RES
           DISPLAY "ARG2 [" ARG2 "] RES [" RES "]"
           STOP RUN.
       END PROGRAM S14LNKDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LNKDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       LINKAGE SECTION.
       01  L.
           05  P PIC X(2).
           05  Q PIC 9(2).
           05  R PIC X(2).
       01  RV.
           05  RV1 PIC X(2).
           05  RV2 PIC 9(2).
       PROCEDURE DIVISION USING L RETURNING RV.
       MAIN-P.
           MOVE Q TO E
           DISPLAY "P [" P "] Q [" E "] R [" R "]"
           SUBTRACT 7 FROM Q
           MOVE R TO RV1
           MOVE Q TO RV2
           EXIT PROGRAM.
       END PROGRAM S14LNKDS.
