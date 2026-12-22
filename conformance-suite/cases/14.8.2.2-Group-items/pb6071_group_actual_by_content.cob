      *>--- conformance-case
      *> id: pb6071_group_actual_by_content
      *> rules: [SR-14.8.2.2-2, 2014-SR-14.8.1.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6071 - an INVOKE argument that is a GROUP passed BY
      *> CONTENT to an ELEMENTARY formal. §2023:14.8.2.2 SR2: "If the
      *> argument is passed by content, the conformance rules are the
      *> same as for a MOVE statement with the argument as the sending
      *> operand and the corresponding formal parameter as the receiving
      *> operand" (§2002:14.7.1.1 is the same words). §2023:14.9.25.4
      *> GR4: a move that is not an elementary move is "treated exactly
      *> as if it were an alphanumeric to alphanumeric elementary move"
      *> (left-justified, space-filled on the right; no numeric
      *> conversion), so each leg shows what the MOVE beside it shows.
      *>   MOVE G  TO X8 : "ABCD    "   INVOKE TX8 BY CONTENT G
      *>   MOVE GN TO N8 : "1234    "   INVOKE TN8 BY CONTENT GN
      *>   MOVE GN TO X4 : "1234"       INVOKE TX  BY CONTENT GN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6071M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C6071.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C6071.
       01 G.
          05 G1 PIC X(2) VALUE "AB".
          05 G2 PIC X(2) VALUE "CD".
       01 GN.
          05 GN1 PIC 9(2) VALUE 12.
          05 GN2 PIC 9(2) VALUE 34.
       01 X8 PIC X(8).
       01 N8 PIC 9(8).
       01 X4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE G TO X8.
           DISPLAY "MOVE X8:" X8 ".".
           MOVE GN TO N8.
           DISPLAY "MOVE N8:" N8 ".".
           MOVE GN TO X4.
           DISPLAY "MOVE X4:" X4 ".".
           INVOKE C6071 "NEW" RETURNING O.
           INVOKE O "TX8" USING BY CONTENT G.
           INVOKE O "TN8" USING BY CONTENT GN.
           INVOKE O "TX" USING BY CONTENT GN.
           STOP RUN.
       END PROGRAM PB6071M.

       IDENTIFICATION DIVISION.
       CLASS-ID. C6071 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING LX.
           DISPLAY "INVOKE X4:" LX ".".
       END METHOD TX.
       METHOD-ID. TX8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(8).
       PROCEDURE DIVISION USING LX.
           DISPLAY "INVOKE X8:" LX ".".
       END METHOD TX8.
       METHOD-ID. TN8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(8).
       PROCEDURE DIVISION USING LN.
           DISPLAY "INVOKE N8:" LN ".".
       END METHOD TN8.
       END OBJECT.
       END CLASS C6071.
