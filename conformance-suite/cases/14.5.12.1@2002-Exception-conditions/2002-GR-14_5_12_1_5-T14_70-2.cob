      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_70-2
      *> rules: [2002-GR-14.5.12.1.5-T14.70, 2014-GR-14.6.12.1.5-T14.81,
      *>    GR-14.6.13.1.6-T13.106]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 (without EC-IMP, Table 14 of
      *> §2014:14.6.12.1.5 and Table 13 of §2023:14.6.13.1.6):
      *> "EC-RAISING-NOT-SPECIFIED | Fatal | EXIT ... RAISING or GOBACK
      *> RAISING an EC-IMP or EC-USER exception condition not specified
      *> in RAISING phrase of procedure division header". SUBE leaves
      *> with EXIT PROGRAM and SUBP with GOBACK, each with the
      *> user-defined condition that its header does not name.
      *> The procedure of MAINP resumes after the first CALL; after the
      *> second it completes normally, and the run unit ends because
      *> the condition is fatal.
      *> Fails if either statement passes on EC-USER-UNDECL (a line
      *> NOT-SPECIFIED is missing) or if the condition is taken for a
      *> nonfatal one (AFTER CALL).
       >>TURN EC-RAISING-NOT-SPECIFIED CHECKING ON
       >>TURN EC-USER-UNDECL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NS-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-RAISING-NOT-SPECIFIED.
       NS-PARA.
           DISPLAY "NOT-SPECIFIED".
           ADD 1 TO N.
           IF N = 1
               RESUME AT NEXT STATEMENT
           END-IF.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           CALL "SUBE".
           DISPLAY "AFTER EXIT PROGRAM".
           CALL "SUBP".
           DISPLAY "AFTER CALL".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       US-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-UNDECL.
       US-PARA.
           DISPLAY "IN HANDLER".
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-PARA.
           DISPLAY "IN SUB".
           RAISE EXCEPTION EC-USER-UNDECL.
           DISPLAY "NOT REACHED".
           GOBACK.
       END PROGRAM SUBP.
       PROGRAM-ID. SUBE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       US-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-UNDECL.
       US-PARA.
           DISPLAY "IN HANDLER OF SUBE".
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-PARA.
           DISPLAY "IN SUBE".
           RAISE EXCEPTION EC-USER-UNDECL.
           DISPLAY "NOT REACHED".
           GOBACK.
       END PROGRAM SUBE.
