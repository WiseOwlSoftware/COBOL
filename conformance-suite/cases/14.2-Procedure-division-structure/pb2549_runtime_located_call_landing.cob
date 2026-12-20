      *>--- conformance-case
      *> id: pb2549_runtime_located_call_landing
      *> rules: [GR-14.2.3-9, GR-14.2.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB2549 - a CALL whose activating element holds no
      *> signature of the activated program lands each BY CONTENT and
      *> BY VALUE argument into the formal's description at run time.
      *> 14.2.3 GR9, BY CONTENT: for "a program for which there is no
      *> program-specifier in the REPOSITORY paragraph of the
      *> activating runtime element" the argument "is moved to this
      *> allocated record without conversion" (case 6: the image 1234
      *> of 12.34); for "a program for which there is a
      *> program-specifier" the record is "a data item with the same
      *> description and the same number of bytes as the formal
      *> parameter" and "if the formal parameter is numeric, a COMPUTE
      *> statement without the ROUNDED phrase" fills it (cases 1-5, 7).
      *> 14.2.3 GR10, BY VALUE: "a data item of the same description
      *> as the formal parameter", filled by the same COMPUTE (case 8).
      *> A CALL by data-name holds no compile-time signature, so its
      *> argument lands at run time; a CALL of a program-prototype-name
      *> lands by the prototype's details, which the prototype
      *> definitions below supply (12.3.8.4 GR10 b)); the two lanes
      *> state one rule, so each case's value is the same either way.
      *> 14.7.5: the COMPUTE has no SIZE ERROR
      *> phrase, so with EC-SIZE-TRUNCATION checking off the low-order
      *> digits are stored (CONFORMANCE DOC-A.1-70: 1234 into 9(3) is
      *> 234), and with it on the activating element's condition is
      *> raised before the program is entered (K1, E1).
      *> kb/Work PB2103 - 12.3.8.3 SR14: P2549N3, P2549N4, P2549S5, P2549V4 are defined AFTER the REPOSITORY
      *> paragraph that names them, so no definition was "specified previously"; the program prototype
      *> definitions ahead of every unit (10.6.2 SR1) supply 12.3.8.4 GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N3 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
       END PROGRAM P2549N3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N4 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P2549N4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549S5 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC S9(5)V9 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION USING L.
       END PROGRAM P2549S5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549V4 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L.
       END PROGRAM P2549V4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2549N3
           PROGRAM P2549N4
           PROGRAM P2549S5
           PROGRAM P2549V4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N4 PIC 9(4) VALUE 1234.
       01 SN PIC S9(3)V99 VALUE -12.34.
       01 D4 PIC 9(2)V99 VALUE 12.34.
       01 TGT PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "01"
           CALL P2549N3 USING BY CONTENT N4
           DISPLAY "02"
           CALL P2549N3 USING BY CONTENT 12
           DISPLAY "03"
           CALL P2549N3 USING BY CONTENT ZERO
           DISPLAY "04"
           CALL P2549S5 USING BY CONTENT SN
           DISPLAY "05"
           MOVE "P2549N3" TO TGT
           CALL TGT USING BY CONTENT N4
           DISPLAY "06"
           MOVE "P2549U4" TO TGT
           CALL TGT USING BY CONTENT D4
           DISPLAY "07"
           CALL P2549N4 USING BY CONTENT D4
           DISPLAY "08"
           CALL P2549V4 USING BY VALUE D4
           CALL "P2549K"
           CALL "P2549E"
           STOP RUN.
       END PROGRAM P2549M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-E PIC ZZ9.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
           MOVE L TO L-E
           DISPLAY "   N3 GOT " L-E
           GOBACK.
       END PROGRAM P2549N3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-E PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           MOVE L TO L-E
           DISPLAY "   N4 GOT " L-E
           GOBACK.
       END PROGRAM P2549N4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549U4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-E PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           MOVE L TO L-E
           DISPLAY "   U4 GOT " L-E
           GOBACK.
       END PROGRAM P2549U4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549S5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-E PIC +99999.9.
       LINKAGE SECTION.
       01 L PIC S9(5)V9 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION USING L.
           MOVE L TO L-E
           DISPLAY "   S5 GOT " L-E
           GOBACK.
       END PROGRAM P2549S5.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2549N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(4) VALUE 1234.
       01 FITS PIC 9(4) VALUE 0123.
       01 TGT PIC X(8) VALUE "P2549N3".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "   EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "K1"
           CALL TGT USING BY CONTENT BIG
           DISPLAY "K2"
           CALL TGT USING BY CONTENT FITS
           GOBACK.
       END PROGRAM P2549K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2549V4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(5) VALUE 12345.
       01 FITS PIC 9(2)V99 VALUE 12.34.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "   EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "E1"
           CALL P2549V4 USING BY VALUE BIG
           DISPLAY "E2"
           CALL P2549V4 USING BY VALUE FITS
           GOBACK.
       END PROGRAM P2549E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549V4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-E PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L.
           MOVE L TO L-E
           DISPLAY "   V4 GOT " L-E
           GOBACK.
       END PROGRAM P2549V4.
