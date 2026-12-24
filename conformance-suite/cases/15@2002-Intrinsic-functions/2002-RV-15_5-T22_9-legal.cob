      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_9-legal
      *> rules: [2002-RV-15.5-T22.9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5, table 22, CHAR-NATIONAL: an integer argument, a
      *> national result, "Character in position Int1 of the national
      *> program collating sequence". The national program collating
      *> sequence is an alphabet of literals that puts C first, so
      *> position 1 is N"C", and N"A" follows it.
      *> N"A" and N"B" share position 2, so they compare equal in
      *> that sequence, and the character returned is the first
      *> defined for the position (§2002:15.14.3 RV2). The values are
      *> therefore converted and compared in the alphanumeric
      *> sequence, where A is not B.
      *> The function itself is the argument of DISPLAY-OF, which
      *> "shall be of class national" (§2002:15.21.2 AR1), so its
      *> result is national; no MOVE converts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"A" ALSO N"B" N"D".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION DISPLAY-OF
               (FUNCTION CHAR-NATIONAL (1)) = "C"
               DISPLAY "POSITION 1 OK"
           ELSE
               DISPLAY "POSITION 1 WRONG"
           END-IF
           IF FUNCTION DISPLAY-OF
               (FUNCTION CHAR-NATIONAL (2)) = "A"
               DISPLAY "POSITION 2 OK"
           ELSE
               DISPLAY "POSITION 2 WRONG"
           END-IF
           STOP RUN.
