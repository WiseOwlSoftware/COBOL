*>--- conformance-case
*> id: w67q_pb1064_invoke_character_channel
*> rules: [GR-14.2.3-8, 2014-GR-14.2.3-8]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1064 - the INVOKE lane of the PB992 character channel.
      *> §2002:14.1.3 GR8: "If the argument is passed by reference, the
      *> activated runtime element operates as if the formal parameter
      *> occupies the same storage area as the argument." A method is an
      *> activated runtime element (§2002:14.8.22.3 GR7d -> 14.1.3), so the
      *> CHARACTERS a method leaves in a BY REFERENCE formal are the
      *> argument's characters. §2002:14.8.24.3 GR2: a move that is not an
      *> elementary move "is treated exactly as if it were an alphanumeric
      *> to alphanumeric elementary move, except that there is no
      *> conversion of data from one form of internal representation to
      *> another" - so a group of spaces moved to a PIC 9(3) formal leaves
      *> three spaces, and the caller's N shows them: [   ], never a
      *> converted [000]. The same holds for a signed item, read back
      *> through an alphanumeric REDEFINES of its four character positions
      *> (12AB), for characters that travel INTO the method (ABC, displayed
      *> there and back), for the RETURNING content ("the result of the
      *> activated method is placed into identifier-4", §2002:14.8.22.3
      *> GR8: XYZ), and for a universal receiver, where "the BY REFERENCE
      *> phrase, if not specified explicitly, is assumed implicitly"
      *> (§2002:14.8.22.2 SR6).
       IDENTIFICATION DIVISION.
       CLASS-ID. W67QCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G.
          05 GX PIC X(3) VALUE SPACES.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING BY REFERENCE L.
           MOVE G TO L
           GOBACK.
       END METHOD M.
       METHOD-ID. S.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G.
          05 GX PIC X(4) VALUE "12AB".
       LINKAGE SECTION.
       01 L PIC S9(4).
       PROCEDURE DIVISION USING BY REFERENCE L.
           MOVE G TO L
           GOBACK.
       END METHOD S.
       METHOD-ID. P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING BY REFERENCE L.
           DISPLAY "IN-P [" L "]"
           GOBACK.
       END METHOD P.
       METHOD-ID. R.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G.
          05 GX PIC X(3) VALUE "XYZ".
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION RETURNING L.
           MOVE G TO L
           GOBACK.
       END METHOD R.
       END OBJECT.
       END CLASS W67QCC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W67QCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE W67QCC.
       01 U  USAGE OBJECT REFERENCE.
       01 N  PIC 9(3) VALUE 5.
       01 SN PIC S9(4) VALUE 7.
       01 SNX REDEFINES SN PIC X(4).
       01 H.
          05 HX PIC X(3) VALUE "ABC".
       01 N2 PIC 9(3) VALUE 1.
       01 N3 PIC 9(3) VALUE 2.
       01 N4 PIC 9(3) VALUE 3.
       PROCEDURE DIVISION.
           INVOKE W67QCC "NEW" RETURNING O
           INVOKE O "M" USING BY REFERENCE N
           DISPLAY "N=[" N "]"
           INVOKE O "S" USING BY REFERENCE SN
           DISPLAY "SN=[" SNX "]"
           MOVE H TO N2
           INVOKE O "P" USING BY REFERENCE N2
           DISPLAY "N2=[" N2 "]"
           INVOKE O "R" RETURNING N3
           DISPLAY "N3=[" N3 "]"
           SET U TO O
           INVOKE U "M" USING N4
           DISPLAY "N4=[" N4 "]"
           STOP RUN.
       END PROGRAM W67QCM.
