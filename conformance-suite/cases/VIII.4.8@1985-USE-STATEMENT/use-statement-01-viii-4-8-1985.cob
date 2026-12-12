      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_8_2
      *> rules: [1985-FMT-VIII.4.8.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.8.2 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RELF
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RFILE.
       ERR-PARA.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE "ABC" TO RREC.
           WRITE RREC.
           CLOSE RFILE.
           OPEN INPUT RFILE.
           READ RFILE.
           DISPLAY "READ " RREC.
           READ RFILE.
           DISPLAY "AFTER " FS.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM USETST.
      *>--- test
      *> id: 1985-GR-VIII_4_8_4-1
      *> rules: [1985-GR-VIII.4.8.4-1]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.8.4 GR1 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO RELA
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           LABEL RECORDS ARE STANDARD.
       01  FA-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       MAIN-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       MAIN-ERR-PARA.
           DISPLAY "MAIN DECL".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT FA.
           MOVE "RECORD1" TO FA-REC.
           WRITE FA-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE FA.
           OPEN INPUT FA.
           READ FA.
           DISPLAY "MAIN READ 1".
           READ FA.
           DISPLAY "MAIN READ 2".
           CLOSE FA.
           CALL "USEIN".
           CALL "USESUB".
           OPEN INPUT FA.
           READ FA.
           DISPLAY "MAIN READ 3".
           READ FA.
           DISPLAY "MAIN READ 4".
           CLOSE FA.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO RELB
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FB
           LABEL RECORDS ARE STANDARD.
       01  FB-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       IN-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       IN-ERR-PARA.
           DISPLAY "INNER DECL".
       END DECLARATIVES.
       IN-SECT SECTION.
       IN-PARA.
           OPEN OUTPUT FB.
           MOVE "RECORD1" TO FB-REC.
           WRITE FB-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE FB.
           OPEN INPUT FB.
           READ FB.
           DISPLAY "INNER READ 1".
           READ FB.
           DISPLAY "INNER READ 2".
           CLOSE FB.
           EXIT PROGRAM.
       END PROGRAM USEIN.
       END PROGRAM USEMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USESUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FC ASSIGN TO RELC
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FC
           LABEL RECORDS ARE STANDARD.
       01  FC-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUB-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       SUB-ERR-PARA.
           DISPLAY "SUB DECL".
       END DECLARATIVES.
       SUB-SECT SECTION.
       SUB-PARA.
           OPEN OUTPUT FC.
           MOVE "RECORD1" TO FC-REC.
           WRITE FC-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE FC.
           OPEN INPUT FC.
           READ FC.
           DISPLAY "SUB READ 1".
           READ FC.
           DISPLAY "SUB READ 2".
           CLOSE FC.
           EXIT PROGRAM.
       END PROGRAM USESUB.
      *>--- test
      *> id: g85_bf10_10
      *> rules: [1985-GR-VIII.4.8.4-1]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.8.4 GR1 - "Declarative procedures may be included in any
      *> COBOL source program irrespective of whether the program contains or is
      *> contained within another program. A declarative is invoked when any of
      *> the conditions described in the USE statement which prefaces the
      *> declarative occurs while the program is being executed. Only a
      *> declarative within the separately compiled program that contains the
      *> statement which caused the qualifying condition is invoked ..."
      *> G85BF1010 (with a declarative) contains G85BF1010I (with its own
      *> declarative); G85BF1010S is a second separately compiled program in the
      *> same source, with its own declarative. Each opens its own relative
      *> file, reads the one record it wrote, then causes the invalid key condition (I-O status 23, §1985:VIII.1.3.4:
      *> READ of relative record 2, which does not exist) with no
      *> INVALID KEY phrase (legal because an applicable USE exists).
      *>   MAIN-DECL / INNER-DECL / SEP-DECL 23 : each program's own
      *>     declarative runs for its own statement, in the containing program,
      *>     the contained one and the separately compiled one.
      *>   ... RESUMED : control returns to the next executable statement
      *>     after the input-output statement (§1985:VIII.4.8.4 GR6: 23 is not a
      *>     critical status, which only 3x and 4x are).
      *> The CALLer's USE ... ON INPUT would qualify for G85BF1010S's input file
      *> too, were declaratives not confined to their own separately compiled
      *> program; it must not run for that file (SEP-DECL alone, once).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1010.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "bf1010m.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS MF-RK
               FILE STATUS IS MF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MF
           LABEL RECORDS ARE STANDARD.
       01  MF-REC                 PIC X(8).
       WORKING-STORAGE SECTION.
       01  MF-ST                  PIC XX.
       01  MF-RK                  PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       M-D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       M-D-P.
           DISPLAY "MAIN-DECL " MF-ST.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-1.
           OPEN OUTPUT MF.
           MOVE 1 TO MF-RK.
           MOVE "M001DATA" TO MF-REC.
           WRITE MF-REC INVALID KEY DISPLAY "W-ERR".
           CLOSE MF.
           OPEN INPUT MF.
           READ MF.
           DISPLAY "MAIN READ " MF-REC.
           MOVE 2 TO MF-RK.
           READ MF.
           DISPLAY "MAIN RESUMED".
           CLOSE MF.
           CALL "G85BF1010I".
           CALL "G85BF1010S".
           DISPLAY "MAIN END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1010I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "bf1010i.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS IF1-RK
               FILE STATUS IS IF1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1
           LABEL RECORDS ARE STANDARD.
       01  IF1-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  IF1-ST                 PIC XX.
       01  IF1-RK                 PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       I-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IF1.
       I-D-P.
           DISPLAY "INNER-DECL " IF1-ST.
       END DECLARATIVES.
       I-MAIN SECTION.
       I-1.
           OPEN OUTPUT IF1.
           MOVE 1 TO IF1-RK.
           MOVE "I001DATA" TO IF1-REC.
           WRITE IF1-REC INVALID KEY DISPLAY "W-ERR".
           CLOSE IF1.
           OPEN INPUT IF1.
           READ IF1.
           DISPLAY "INNER READ " IF1-REC.
           MOVE 2 TO IF1-RK.
           READ IF1.
           DISPLAY "INNER RESUMED".
           CLOSE IF1.
           EXIT PROGRAM.
       END PROGRAM G85BF1010I.
       END PROGRAM G85BF1010.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1010S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "bf1010s.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS SF-RK
               FILE STATUS IS SF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           LABEL RECORDS ARE STANDARD.
       01  SF-REC                 PIC X(8).
       WORKING-STORAGE SECTION.
       01  SF-ST                  PIC XX.
       01  SF-RK                  PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       S-D-P.
           DISPLAY "SEP-DECL " SF-ST.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-1.
           OPEN OUTPUT SF.
           MOVE 1 TO SF-RK.
           MOVE "S001DATA" TO SF-REC.
           WRITE SF-REC INVALID KEY DISPLAY "W-ERR".
           CLOSE SF.
           OPEN INPUT SF.
           READ SF.
           DISPLAY "SEP READ " SF-REC.
           MOVE 2 TO SF-RK.
           READ SF.
           DISPLAY "SEP RESUMED".
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM G85BF1010S.
      *>--- test
      *> id: 1985-GR-VIII_4_8_4-2
      *> rules: [1985-GR-VIII.4.8.4-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.8.4 GR2: "Within a declarative procedure, there
      *> must be no reference to any nondeclarative procedures." The
      *> legal form: the USE procedure references only declarative
      *> procedures (a PERFORM of RL-ERR-NOTE and a GO TO RL-ERR-END).
      *> The second READ finds no next record (I-O status 10,
      *> §1985:VIII.1.3.4) and has no AT END phrase, so the USE
      *> procedure runs (GR5), and control returns to the DISPLAY after
      *> the READ (GR6). WiseOwl warns (COBOL2375) on the violating
      *> form, a reference to a nondeclarative procedure
      *> (docs/CONFORMANCE.md D-DECLREF; kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFRL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL-FILE ASSIGN TO "drefrl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RL-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RL-FILE.
       01  RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  RL-STATUS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RL-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RL-FILE.
       RL-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " RL-STATUS.
           PERFORM RL-ERR-NOTE.
           GO TO RL-ERR-END.
       RL-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       RL-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       RL-ERR-END.
           EXIT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT RL-FILE.
           MOVE "REC-0001" TO RL-REC.
           WRITE RL-REC.
           CLOSE RL-FILE.
           OPEN INPUT RL-FILE.
           READ RL-FILE.
           DISPLAY "READ 1 STATUS " RL-STATUS " " RL-REC.
           READ RL-FILE.
           DISPLAY "READ 2 STATUS " RL-STATUS.
           CLOSE RL-FILE.
           EXIT PROGRAM.
       END PROGRAM DREFRL.
      *>--- test
      *> id: 1985-GR-VIII_4_8_4-2-nondeclarative-reference
      *> rules: [1985-GR-VIII.4.8.4-2]
      *> flag: {kind: syntax, at: [85], why: "the reference to a nondeclarative procedure is found from the names of the program alone"}
      *> control: 1985-GR-VIII_4_8_4-2
      *> portable: unverified
      *>---
      *> §1985:VIII.4.8.4 GR2: "Within a declarative procedure, there must be no
      *> reference to any nondeclarative procedures." The line whose
      *> sequence number area reads << PERFORMs P-1, a procedure of the
      *> nondeclarative part: the violation. Its control 1985-GR-VIII_4_8_4-2
      *> performs a declarative paragraph there. WiseOwl compiles it and
      *> warns (COBOL2375, docs/CONFORMANCE.md D-DECLREF; kb/Work PB4995,
      *> PB5461).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFRLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL-FILE ASSIGN TO "drefrl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RL-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RL-FILE.
       01  RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  RL-STATUS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RL-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RL-FILE.
       RL-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " RL-STATUS.
<<         PERFORM P-1.
           GO TO RL-ERR-END.
       RL-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       RL-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       RL-ERR-END.
           EXIT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT RL-FILE.
           MOVE "REC-0001" TO RL-REC.
           WRITE RL-REC.
           CLOSE RL-FILE.
           OPEN INPUT RL-FILE.
           READ RL-FILE.
           DISPLAY "READ 1 STATUS " RL-STATUS " " RL-REC.
           READ RL-FILE.
           DISPLAY "READ 2 STATUS " RL-STATUS.
           CLOSE RL-FILE.
           STOP RUN.
      *>--- test
      *> id: pb370_use_file_beats_mode-use-85
      *> rules: [1985-GR-VIII.4.8.4-5]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of pb370_use_file_beats_mode, the F1 leg. §1985:VIII.4.8.4 GR5: the procedures of a USE statement
      *> "are executed by the input-output control system after completion of the standard input-output exception routine upon the
      *> unsuccessful execution of an input-output operation"; a. a file-name-1 USE runs for that file, b. an INPUT USE for a file
      *> open in the input mode. The OPEN INPUT of the absent file ends with 35, the one critical status of the run; F1 is named by a USE procedure of its own, which runs although the INPUT procedure, written first, also applies. The
      *> procedure ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor), so the line it
      *> displays shows which procedure ran.
      *> ISO §2023:14.9.49.4 GR5: "Within a given procedure division, a USE
      *> statement specifying file-name-1 takes precedence over any USE
      *> statements specifying an INPUT, OUTPUT, I-O, or EXTEND phrase."
      *> GR3: "The first declarative that satisfies the selection
      *> criteria is executed and no other declaratives are executed",
      *> with a) (file-name-1 specified) examined before b) (not
      *> specified); and GR6 b) runs an INPUT procedure for a file
      *> opened in the input mode "except those files referenced by
      *> file-name-1 in another USE statement specifying the same
      *> condition". The two declaratives are written MODE FIRST, FILE
      *> SECOND, so a selection by source order would run the mode one;
      *> the rule's precedence is by tier, not by order.
      *>   F2  absent, opened INPUT, no file-scoped USE names it: the
      *>       INPUT procedure runs (the control - the mode arm is
      *>       live).
      *>   F1  absent, opened INPUT, named by the file-scoped USE: ONLY
      *>       the file procedure runs, although the INPUT one, written
      *>       first, also matches the mode.
      *> '35' is the §2023:9.1.13.6 GR5 value for OPEN INPUT of an absent
      *> non-optional file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370UG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb370uf-absent-1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "pb370uf-absent-2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-MODE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-MODE-P.
           DISPLAY "MODE-USE " ST1 " " ST2.
           EXIT PROGRAM.
       D-FILE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-FILE-P.
           DISPLAY "FILE-USE " ST1.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "--" TO ST1
           OPEN INPUT F1
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM PB370UG.
