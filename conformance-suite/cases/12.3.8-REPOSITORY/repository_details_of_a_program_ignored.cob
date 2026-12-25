      *>--- conformance-case
      *> id: repository_details_of_a_program_ignored
      *> rules: [GR-12.3.8.4-10, 2014-GR-12.3.7.3-10,
      *>    2002-GR-12.2.7.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> files: [RDIPA.cbl, RDIPBT.cbl]
      *> compilations: ["RDIPA.cbl update", "RDIPBT.cbl update",
      *>    "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR10 a) (§2014:12.3.7.3 GR10 and
      *> §2002:12.2.7.3 GR10 the same): for a program definition
      *> "specified previously in the same compilation group, the
      *> details are taken from that program definition, which is the
      *> program that will be called, and the details in the external
      *> repository are ignored"; b) for a program prototype
      *> definition of the group "the details are taken from that
      *> program prototype definition and the details in the external
      *> repository are ignored".
      *> The external repository has the definition of RDIPA, whose
      *> one parameter is PIC X(4), and the prototype of RDIPB, which
      *> has two parameters. In this group both have one parameter PIC
      *> 9(8). RDIPA is defined before the caller RDIPC and adds 1 to
      *> it: 41 + 1 = 42. RDIPB has its prototype first and its
      *> definition after the caller, and adds 2: 42 + 2 = 44.
      *> Fails if the details of the external repository come first:
      *> the CALL is refused for its arguments, or the program of the
      *> repository, which shows CALLED, is called.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIPB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  N PIC 9(8).
       PROCEDURE DIVISION USING N.
       END PROGRAM RDIPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIPM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RDIPC"
           STOP RUN.
       END PROGRAM RDIPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIPA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  N PIC 9(8).
       PROCEDURE DIVISION USING N.
       MAIN-P.
           ADD 1 TO N
           GOBACK.
       END PROGRAM RDIPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM RDIPA
           PROGRAM RDIPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9(8) VALUE 41.
       01  K-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL RDIPA USING K
           MOVE K TO K-E
           DISPLAY "DEFINITION" K-E
           CALL RDIPB USING K
           MOVE K TO K-E
           DISPLAY "PROTOTYPE" K-E
           GOBACK.
       END PROGRAM RDIPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIPB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  N PIC 9(8).
       PROCEDURE DIVISION USING N.
       MAIN-P.
           ADD 2 TO N
           GOBACK.
       END PROGRAM RDIPB.
